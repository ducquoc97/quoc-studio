#!/usr/bin/env bash
# Add (or remove) the quoc-studio UserPromptSubmit hook in Claude Code and Codex.
# Usage: install.sh [claude|codex|all] [--remove] [--dry-run]
# Only touches its own entry. Other hooks stay. A backup (.quoc-bak) is written before any change.
# Env: CLAUDE_SETTINGS (default ~/.claude/settings.json), CODEX_HOOKS (default ~/.codex/hooks.json).
set -eu
here="$(cd -- "$(dirname -- "$0")" && pwd)"
target=all; mode=add; dry=0
for a in "$@"; do
  case "$a" in
    claude|codex|all) target="$a" ;;
    --remove) mode=remove ;;
    --dry-run) dry=1 ;;
    *) echo "usage: install.sh [claude|codex|all] [--remove] [--dry-run]" >&2; exit 2 ;;
  esac
done
command -v python3 >/dev/null || { echo "install.sh needs python3" >&2; exit 1; }

run() { # harness file
  python3 - "$1" "$2" "$mode" "$dry" "$here/inject.sh" <<'PY'
import json, os, shutil, sys
harness, path, mode, dry, script = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4] == "1", sys.argv[5]
cmd = '"%s" %s' % (script, harness)
mark = 'inject.sh" %s' % harness
data = {}
if os.path.exists(path):
    with open(path) as f:
        data = json.load(f)
hooks = data.setdefault("hooks", {})
groups = hooks.setdefault("UserPromptSubmit", [])
def ours(h): return mark in h.get("command", "")
found = [h for g in groups for h in g.get("hooks", []) if ours(h)]
if mode == "add":
    if found:
        print("%s: already installed" % harness); sys.exit(0)
    groups.append({"matcher": "", "hooks": [{"type": "command", "command": cmd, "timeout": 5}]})
else:
    if not found:
        print("%s: not installed" % harness); sys.exit(0)
    for g in groups:
        g["hooks"] = [h for h in g.get("hooks", []) if not ours(h)]
    hooks["UserPromptSubmit"] = [g for g in groups if g.get("hooks")]
    if not hooks["UserPromptSubmit"]:
        del hooks["UserPromptSubmit"]
if dry:
    print("%s: would %s in %s" % (harness, mode, path)); sys.exit(0)
os.makedirs(os.path.dirname(path), exist_ok=True)
if os.path.exists(path):
    shutil.copy2(path, path + ".quoc-bak")
with open(path + ".tmp", "w") as f:
    json.dump(data, f, indent=2); f.write("\n")
os.replace(path + ".tmp", path)
print("%s: %s done in %s" % (harness, mode, path))
if harness == "codex" and mode == "add":
    print("codex: open Codex once and approve the new hook when it asks.")
PY
}
case "$target" in claude|all) run claude "${CLAUDE_SETTINGS:-$HOME/.claude/settings.json}" ;; esac
case "$target" in codex|all) run codex "${CODEX_HOOKS:-$HOME/.codex/hooks.json}" ;; esac
