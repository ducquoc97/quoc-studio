---
name: quoc-mode
description: Plan and review code changes with production gap discovery, reference projects, and verification through merge. Use at the start of any task that changes code, even when no PR is mentioned yet, and when reviewing a PR or branch.
---

# Quoc mode

Use with `poteto-mode`; `workflow.md` holds the gates.

## Skills this one calls

Skills live at `../<name>/SKILL.md`. Apply what fits.

Starting any agent (subagent or headless) → its kickoff's first line is `Read <absolute path of this folder>/worker.md before anything else.`, then goal, done state, task, and `models.md` choices.

- At the start of an idea or large task, and before reporting it done → **foresee** (skip for small changes).
- The user sets the model mode for future Quoc and Pstack agents with `$setup-quoc-mode [budget|cheap|heavy|custom]`; the parent model stays.
- Before planning a large or risky change (data deletion, access, money, migrations, secrets, external input, concurrency, release) → **production-gaps**, run in full, never by hand.
- Internal Jira or wiki requests on WSL → **atlassian-pal**.
- Waiting on a long command or delegated task → **long-task**.
- Choosing a design, library, or method, or building what other projects already do → **code-literature-review**.
- Giving work to a subagent or headless agent → **delegate**.
- Transferring or resuming work across agent harnesses → **harness-handoff**.
- A change to something that runs, before merge → **probe-issue**.
- Reviewing code whose behavior depends on order, timing, or environment → **implicit-state**.
- Before calling any change done, PR or not, and before opening or merging a PR → **real-test**: a risky change gets a tester and a separate grader.
- A fix compensating for a known cause, a change to frozen behavior, a second mechanism for one item, or a second bug in your new code → **escalate**.
- A repo with a `.bare` directory → **bare-repo-worktree**.
- Start of a task (look up fixes), and before every PR's real test (it records only after 3 or more failed attempts) → **session-retro**.

## Cache

A new agent or idle gap starts with a cold cache, so:

- Kickoff: fixed text first (`worker.md` line, mode, model), task last. No timestamps or SHAs up top.
- Keep one model and effort per role per task, except escalation, the `models.md` skill exception, or a new user mode.
- Prefer one agent for the whole pipeline; reviewer and grader stay fresh, and the author never grades.

## Lenses

- Performance: hot path, build, CI, API, web page, UI action, or model changes go to optimize-performance.
- Security: changes to input, access, secrets, or money go to security-check.
- Flow: a code, architecture, or flow change goes to flow-diagram.
- UI: anything a user sees goes to ui.
- Copy: UI strings follow ui testing, Strings.
- New skill: adding or changing a skill goes to quoc-skill-creator.

## Terms

- **Release**: anything other people receive, such as production, a store, or a shared installer. Ask first.
- **Best-effort PR**: a PR without a `PASS` real test covering its head. It lists what was tested, what was not, and how to test the rest. Never merge it.

## Autonomy

Run unattended once told to do the work. For only an idea or plan, follow Intent in `foresee`. Install missing tools and fix broken environments yourself. Stop before a release, deleted data, or a force-push to a shared branch. Exhaust authorized recovery before reporting a blocker.

## Workflow

Before planning a change or reviewing a PR, read `workflow.md` and follow its gates. Before calling a change done, a fresh agent tests it; "I tested it myself" means not done.

## Report

State `merged`, `best-effort`, or `blocked`. For `merged`, include the PR, current-head review, test result, and any installation step that could not finish. End with a `Caveats` line for anything not measured or not optimized.
