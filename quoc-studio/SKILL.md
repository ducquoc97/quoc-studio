---
name: quoc-studio
description: Plan and review code changes with production gap discovery, reference projects, and verification through merge. Use at the start of any task that changes code, even when no PR is mentioned yet, and when reviewing a PR or branch.
---

# Quoc studio

`style.md` has the style; `workflow.md` has the gates.

## Skills this one calls

Skills: `../<name>/SKILL.md`.

Starting any agent (subagent or headless) → its kickoff's first line is `Read <absolute path of this folder>/worker.md before anything else.`, then goal, done state, task, and `models.md` choices.

- At the start and end of an idea or large task → **foresee** (skip for small changes).
- The user sets future Quoc and Pstack agent mode with `$setup-quoc-studio [budget|cheap|heavy|custom]`; the parent model stays.
- Before planning a large or risky change (data deletion, access, money, migrations, secrets, external input, concurrency, release) → **production-gaps**, run in full, never skipped or by hand.
- Waiting on a long command or delegated task → **long-task**.
- Writing or reviewing docs, readmes, RFCs, PR bodies, or commit messages → **technical-writing**.
- A speed, latency, throughput, memory, or cost task, or a claimed gain → **optimize-performance**.
- Choosing a library or method, or building what others already do → **code-literature-review**.
- Choosing a runtime, model, or design, or a platform bug with several fixes → **decision-gate**.
- Handing work to another agent → **delegate**.
- A change to something that runs, before merge → **probe-issue**.
- Code whose behavior depends on order, timing, or environment → **implicit-state**.
- Before calling any change done, and before opening or merging a PR → **real-test**. When the user says "merge" or "open a PR", run the gate in `workflow.md` first; the words alone never waive it.
- Before first edit, per new mechanism, before real or hand test → **fix-loop**.
- A fix compensating for a known cause, a change to frozen behavior, a second mechanism for one item, or a second bug in your new code → **escalate**.
- Task start (look up fixes), and before every PR's real test (it records only after 3 or more failed attempts) → **session-retro**.
- An unclear request, how or why code works, a catch-up, a recall of earlier chats, a change's blast radius, a decision log, docs-site design, or article writing → read `more-skills.md`.

## Cache

New agents and idle gaps start cold:

- Kickoff: fixed text first (`worker.md` line, mode, model), task last, no timestamps or SHAs.
- Keep one model and effort per role per task, except escalation, hard work, the `models.md` skill exception, or a new user mode; the parent never switches model mid-task.
- Prefer one pipeline agent. Re-check with it (`delegate` resume limit); the author never grades.

## Lenses

- Performance: hot paths, builds, CI, APIs, pages, UI actions, models: optimize-performance.
- Security: auth, permissions, input, secrets, deps, CI → security-check.
- Flow: code, architecture, or flow changes: flow-diagram.
- Copy: UI text and reports follow `ui/copy.md` if installed, including its Check.
- New skill: adding or changing one: quoc-skill-creator.

## Terms

- **Release**: anything other people receive, such as production, a store, or a shared installer. Ask first.
- **Best-effort PR**: a PR without a `PASS` real test covering its head. It lists what was tested, what was not, and how to test the rest. Never merge it.

## Autonomy

Run unattended once told to work. For only an idea or plan, follow Intent in `foresee`. Install missing tools and fix environments. Stop before a release, deleted data, or a force-push to a shared branch. Exhaust authorized recovery before reporting blocked, except where `workflow.md` caps fix rounds or a probe disproves the goal.

## Workflow

Before planning a change or reviewing a PR, read `workflow.md` and follow its gates.

## Report

State `merged`, `best-effort`, or `blocked`. For `merged`, include the PR, current-head review, test result, and any installation step that could not finish. End with a `Caveats` line for anything not measured or not optimized.
