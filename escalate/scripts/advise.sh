#!/usr/bin/env bash
# Ask the newest strongest model for a read-only second opinion on a brief.
set -euo pipefail

usage() {
  echo "usage: advise.sh [--vendor openai|anthropic] [--effort LEVEL] [--dir REPO] BRIEF_FILE" >&2
  exit 2
}

vendor=openai
effort=xhigh
dir=$PWD
brief=
while [ $# -gt 0 ]; do
  case $1 in
    --vendor) vendor=${2:?}; shift 2 ;;
    --effort) effort=${2:?}; shift 2 ;;
    --dir) dir=${2:?}; shift 2 ;;
    -h|--help) usage ;;
    *) [ -z "$brief" ] || usage; brief=$1; shift ;;
  esac
done
[ -n "$brief" ] && [ -f "$brief" ] || usage

prompt="You are a read-only senior advisor. Do not edit files. Read the brief and the files it points to, then answer: is there a smaller fix that removes the cause, does the plan change behavior the user did not ask for or compensate downstream of a known cause instead of removing it, and what would you delete? End with a verdict line: KEEP PLAN, USE SMALLER FIX: <one sentence>, or ASK USER: <question>.

$(cat "$brief")"

latest_sol() {
  local cache=${CODEX_HOME:-$HOME/.codex}/models_cache.json
  [ -f "$cache" ] || return 1
  jq -r '.models[].slug' "$cache" | grep -E '^gpt-[0-9]+(\.[0-9]+)*-sol$' | sort -V | tail -n 1
}

case $vendor in
  openai)
    model=${ADVISE_MODEL:-$(latest_sol || true)}
    [ -n "$model" ] || { echo "advise.sh: no gpt-*-sol model in the Codex models cache; set ADVISE_MODEL" >&2; exit 1; }
    out=$(mktemp)
    log=$(mktemp)
    trap 'rm -f "$out" "$log"' EXIT
    printf '%s' "$prompt" | codex exec -m "$model" -c "model_reasoning_effort=\"$effort\"" \
      -s read-only --skip-git-repo-check --ephemeral -C "$dir" -o "$out" - >"$log" 2>&1 \
      || { cat "$log" >&2; exit 1; }
    echo "advisor: $model ($effort)"
    cat "$out"; echo
    ;;
  anthropic)
    model=${ADVISE_MODEL:-opus}
    echo "advisor: $model ($effort)"
    cd "$dir"
    printf '%s' "$prompt" | claude -p --model "$model" --effort "$effort" --permission-mode plan
    ;;
  *) usage ;;
esac
