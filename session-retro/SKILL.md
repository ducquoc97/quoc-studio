---
name: session-retro
description: Use before the real test of every PR, where it records a fix only after 3 or more failed attempts, and at the start of a task to look up known fixes.
---

# Session retro

Turn a hard-won fix into something the next fresh session gets for free. Notes live in the repo's `docs/agents/retro.md`, committed with the PR.

## Look up (start of a task)

If the file exists, `grep '^## ' docs/agents/retro.md`, then print only the matching section with `awk -v a='<area>' '/^## /{p=($0=="## "a)} p' docs/agents/retro.md`. No match means read nothing more. Look up again on the first environment error (missing library, toolchain, path, permission) and after every context compaction, because a long session loses its own notes. Lookup only reads. Run an entry's check only if it is read-only, and when it fails, drop the entry during Record in the task worktree.

## Record (before the real test, same PR)

Record only when one problem took 3 or more failed attempts. Otherwise drop any entry whose check failed at lookup and commit that deletion before the real test, put `Retro: none, <n> dropped` in the PR body (`<n>` is 0 when nothing was dropped), add no entry, and stop. When recording, first create `docs/agents/retro.md` with the heading `# Retro` if it is missing or empty.

1. **List the attempts** from your own context: tried, result, why it failed. Never read whole session logs. To recover a detail, grep your own session log for the error text only. Done when the working way and the cause are one line each.
2. **Pick the cheapest durable fix**, first that applies. (a) Structural, when one applies: a small change to code, script, or config in the task's scope so the problem cannot recur. A change of behavior the user did not ask for goes through `escalate`. (b) A general rule in the skill that owns the area, via `quoc-skill-creator`. (c) An entry in `retro.md`.
3. **Write the entry.** The area is a lowercase tool or kind of task, not the case. Grep the headings and reuse one that fits, and extend a matching entry instead of adding a duplicate (an extended entry counts as an entry). An entry is at most 5 lines: date, the fast way, why the obvious ways fail, and a read-only check command that proves it still holds. Write at most 5 entries per task. Keep at most 8 per area, deleting the oldest over that.
4. **Prune** every entry you opened: delete it when its check fails or its cause is now fixed structurally.

Done when the fix or entry is committed and the PR body says `Retro: <n> structural, <n> rule, <n> entry, <n> dropped`.

Example entry:

```
## <area>
- 2026-01-01: <fast way>. Slow: <obvious way and why>. Check: `<command>`
```
