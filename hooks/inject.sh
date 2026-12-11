#!/usr/bin/env bash
# UserPromptSubmit hook: tell the agent to load quoc-studio before it answers.
# Usage: inject.sh claude|codex
# QUOC_STUDIO_DIR: skills folder that holds quoc-studio. Default: first of ~/.claude/skills, ~/.agents/skills that has it.
# QUOC_STUDIO_HOOK=off: print nothing for this session.
set -eu
[ "${QUOC_STUDIO_HOOK:-on}" = off ] && exit 0
harness="${1:-claude}"
case "$harness" in claude|codex) ;; *) echo "inject.sh: harness must be claude or codex" >&2; exit 2 ;; esac
dir="${QUOC_STUDIO_DIR:-}"
if [ -z "$dir" ]; then
  for d in "$HOME/.claude/skills" "$HOME/.agents/skills"; do
    [ -f "$d/quoc-studio/SKILL.md" ] && { dir="$d"; break; }
  done
fi
[ -f "$dir/quoc-studio/SKILL.md" ] || { echo "inject.sh: quoc-studio not found; set QUOC_STUDIO_DIR" >&2; exit 0; }
case "$dir" in *[[:cntrl:]]*) echo "inject.sh: skills path has control characters" >&2; exit 0 ;; esac
dir="${dir//\\/\\\\}"; dir="${dir//\"/\\\"}"
tail="Then read $dir/quoc-studio/style.md. If this prompt says, in any language, that your last output was wrong, too long, unclear, or missing something, fix it, then"
case "$harness" in
  claude) msg="Always load the quoc-studio skill with the Skill tool for every prompt, before anything else, including questions, merge or open-PR requests, and non-code tasks. $tail load the session-retro skill with the Skill tool." ;;
  codex)  msg="Always read $dir/quoc-studio/SKILL.md for every prompt, before anything else, including questions, merge or open-PR requests, and non-code tasks. $tail read $dir/session-retro/SKILL.md." ;;
esac
printf '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"%s"}}' "$msg"
