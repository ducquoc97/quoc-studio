# Prompt hook

The hook adds a short reminder to every prompt so the agent loads `quoc-studio` first. It costs a few hundred tokens per prompt, including small questions. The user asking for it is the consent; install nothing otherwise.

## Claude Code and Codex

1. Find `hooks/install.sh` in the repo root, one level above this skill's real folder (`git -C <this folder> rev-parse --show-toplevel`). If the skills were copied one folder at a time, it is missing: tell the user to clone the repo and run the script from there. Done when the script path exists or the user has that instruction.
2. Pick the harness from the argument. With none, use the harness you run in. Run `hooks/install.sh <harness> --dry-run`, then the same without `--dry-run`.
3. A symlinked settings file (home-manager, dotfiles) is refused, and the script prints the command to add. Pass that command on to the user. Do not edit the link target on your own.
4. Codex asks the user to approve the new hook on its next start. Say so.
5. `remove` runs the script with `--remove`.

Done when the script reports `done` or `already installed`, or the refusal text is relayed.

## Any other harness (Hermes, Devin, and so on)

There is no installer. Read that harness's own docs for two facts: where it loads skills, and whether it has a prompt-submit hook. Do not guess either. Then test it yourself:

| Step | How | Pass when |
|---|---|---|
| Discover | Put `quoc-studio` and `session-retro` where the harness loads skills. Start a fresh session and ask it to list its skills | `quoc-studio` is listed |
| Load | In a fresh session, ask a trivial question with no mention of Quoc | The transcript shows `quoc-studio/SKILL.md` read before the answer |
| Hook | If it has a prompt hook, run `hooks/inject.sh claude` (or `codex`) and make the hook print that output | The Load row passes without any extra instruction |
| Fallback | With no hook, add one line to its always-loaded instruction file: `Load quoc-studio before every task.` | The Load row passes |

Run each row in a fresh session and in a temp project, so the result does not depend on earlier chats. Report one line per row: pass, fail, or not supported, with the transcript line that proves it. Never report a pass from a session that already had the skill loaded.
