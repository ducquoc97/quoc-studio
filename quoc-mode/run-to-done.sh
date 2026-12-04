#!/usr/bin/env bash
# Rerun a fresh headless agent until the run reaches a terminal status.
# Status file grammar (one line): running | merged <PR URL> | best-effort <PR URL> | blocked <reason>
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
Usage: run-to-done.sh --agent codex|claude|copilot|opencode|<command> --brief FILE [--dir REPO] [--max N]
       run-to-done.sh --agent ... --state DIR [--dir REPO] [--max N]   # resume a run

Exit: 0 merged, 3 best-effort, 4 blocked, 1 iteration limit reached.
A <command> is run in REPO with the prompt as its only argument.
EOF
  exit 2
}

agent='' brief='' state='' dir=$PWD max=20
while [ $# -gt 0 ]; do
  case $1 in
    --agent) agent=${2:?}; shift 2 ;;
    --brief) brief=${2:?}; shift 2 ;;
    --state) state=${2:?}; shift 2 ;;
    --dir) dir=${2:?}; shift 2 ;;
    --max) max=${2:?}; shift 2 ;;
    *) usage ;;
  esac
done
[ -n "$agent" ] || usage
dir=$(cd -- "$dir" && pwd)
skill_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

if [ -n "$state" ]; then
  [ -f "$state/brief.md" ] || { echo "no run at $state" >&2; exit 2; }
else
  [ -f "$brief" ] || usage
  state=${XDG_STATE_HOME:-$HOME/.local/state}/run-to-done/$(date +%Y%m%d-%H%M%S)-$$
  mkdir -p "$state"
  cp -- "$brief" "$state/brief.md"
  : >"$state/log.md"
  echo running >"$state/status"
fi
echo "run state: $state" >&2

run_agent() {
  case $agent in
    codex) codex exec --dangerously-bypass-approvals-and-sandbox -C "$dir" "$1" ;;
    claude) (cd "$dir" && claude -p --dangerously-skip-permissions "$1") ;;
    copilot) (cd "$dir" && copilot -p "$1" --allow-all --no-ask-user) ;;
    opencode) opencode run --auto --dir "$dir" "$1" ;;
    *) (cd "$dir" && "$agent" "$1") ;;
  esac
}

# The agent's own word is not enough. The PR must belong to the repo in $dir, be merged,
# and its latest verdict comment must have the first line "PASS <SHA>" naming its head, and
# its latest review comment must have the first line "REVIEW <SHA> <model>" naming its head.
# The script cannot judge model strength; that stays with the reviewer and the user.
verify_merged() {
  local repo num
  repo=$(cd "$dir" && gh repo view --json nameWithOwner --jq .nameWithOwner) || return 1
  case $1 in
    "https://github.com/$repo/pull/"*) num=${1#"https://github.com/$repo/pull/"} ;;
    *) num=$1 ;;
  esac
  [[ $num =~ ^[0-9]+$ ]] || return 1
  gh pr view "$num" -R "$repo" --json state,headRefOid,comments | jq -e '
    .headRefOid as $head
    | ([.comments[].body | split("\n")[0] | select(test("^(PASS|FAIL) [0-9a-f]{7,40}$"))] | last) as $verdict
    | ([.comments[].body | split("\n")[0] | select(test("^REVIEW [0-9a-f]{7,40} [^ ]+"))] | last) as $review
    | .state == "MERGED" and $verdict != null and $review != null
      and ($head | startswith($review | split(" ")[1]))
      and ($verdict | startswith("PASS "))
      and ($head | startswith($verdict | split(" ")[1]))
  ' >/dev/null
}

for ((i = 1; i <= max; i++)); do
  prompt="Read $skill_dir/worker.md before anything else. Then read $skill_dir/SKILL.md and follow it. You are iteration $i of an unattended run in $dir.
Task brief: $state/brief.md. Progress log: $state/log.md. Read the log first and continue where it stops.
Before you exit, append what you did and the exact next step to the log.
When the run ends, overwrite $state/status with one line:
- merged <PR URL>, after the PR merged with a PASS at its head and the After merge steps finished
- best-effort <PR URL>, when no PASS is possible and the PR says why
- blocked <reason>, when the next step is a release, another irreversible action, or a merge the user must make for an approved exception
Otherwise leave it as running. A fresh agent continues from the log."

  run_agent "$prompt" || printf '\niteration %d: agent exited with status %d\n' "$i" "$?" >>"$state/log.md"

  line=$(head -n 1 "$state/status" 2>/dev/null || true)
  kind=${line%% *}
  rest=${line#"$kind"}
  rest=${rest# }
  case $kind in
    merged)
      if verify_merged "$rest"; then echo "merged: $rest"; exit 0; fi
      echo running >"$state/status"
      printf '\niteration %d: rejected "merged %s". It must be a merged PR in this repo whose latest verdict comment starts with "PASS <head SHA>".\n' "$i" "$rest" >>"$state/log.md"
      ;;
    best-effort) echo "best-effort: $rest"; exit 3 ;;
    blocked) echo "blocked: $rest"; exit 4 ;;
  esac
done

echo "stopped after $max iterations, status still running. Resume with --state $state" >&2
exit 1
