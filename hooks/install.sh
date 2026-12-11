#!/usr/bin/env bash
# Add (or remove) the quoc-studio UserPromptSubmit hook in Claude Code and Codex.
# Usage: install.sh [claude|codex|all] [--remove] [--dry-run]
# Only touches its own entry. Other hooks stay. The first backup (.quoc-bak) is kept; later runs do not overwrite it.
# Refuses a symlinked file (home-manager, dotfiles): edit the source of the link instead.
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
import json, os, shlex, shutil, sys, tempfile
harness, path, mode, dry, script = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4] == "1", sys.argv[5]
def die(msg):
    print("%s: %s" % (harness, msg), file=sys.stderr); sys.exit(1)
tag = "# quoc-studio-hook:%s" % harness
cmd = "%s %s %s" % (shlex.quote(script), harness, tag)
def ours(h):
    return h.get("command", "").rstrip().endswith(tag)
def strip(groups):
    # Remove our entries. Touch only groups that held one; drop such a group only if we emptied it.
    out = []
    for g in groups:
        hs = g.get("hooks", [])
        if any(ours(h) for h in hs):
            g["hooks"] = [h for h in hs if not ours(h)]
            if not g["hooks"]:
                continue
        out.append(g)
    return out
if os.path.islink(path):
    die("%s is a symlink; edit the file it points to, or add the hook there by hand (command: %s)" % (path, cmd))
data = {}
if os.path.exists(path):
    try:
        with open(path) as f:
            data = json.load(f)
    except ValueError as e:
        die("%s is not valid JSON (%s); nothing changed" % (path, e))
    if not isinstance(data, dict):
        die("%s is not a JSON object; nothing changed" % path)
hooks = data.setdefault("hooks", {})
groups = hooks.setdefault("UserPromptSubmit", [])
found = [h for g in groups for h in g.get("hooks", []) if ours(h)]
if mode == "add":
    if len(found) == 1 and found[0].get("command") == cmd:
        print("%s: already installed" % harness); sys.exit(0)
    groups[:] = strip(groups)  # drop a stale entry, for example from a moved checkout
    groups.append({"matcher": "", "hooks": [{"type": "command", "command": cmd, "timeout": 5}]})
else:
    if not found:
        print("%s: not installed" % harness); sys.exit(0)
    kept = strip(groups)
    if kept:
        hooks["UserPromptSubmit"] = kept
    else:
        del hooks["UserPromptSubmit"]
if dry:
    print("%s: would %s in %s" % (harness, mode, path)); sys.exit(0)
d = os.path.dirname(path) or "."
os.makedirs(d, exist_ok=True)
if os.path.exists(path) and not os.path.exists(path + ".quoc-bak"):
    shutil.copy2(path, path + ".quoc-bak")
fd, tmp = tempfile.mkstemp(dir=d, prefix=".quoc-")
try:
    with os.fdopen(fd, "w") as f:
        json.dump(data, f, indent=2); f.write("\n")
    if os.path.exists(path):
        shutil.copymode(path, tmp)
    os.replace(tmp, path)
except BaseException:
    if os.path.exists(tmp): os.remove(tmp)
    raise
print("%s: %s done in %s" % (harness, mode, path))
if harness == "codex" and mode == "add":
    print("codex: open Codex once and approve the new hook when it asks.")
PY
}
case "$target" in claude|all) run claude "${CLAUDE_SETTINGS:-$HOME/.claude/settings.json}" ;; esac
case "$target" in codex|all) run codex "${CODEX_HOOKS:-$HOME/.codex/hooks.json}" ;; esac
