---
name: quoc-mode
description: Plan and review code changes with production gap discovery, reference projects, and verification through merge. Use at the start of any task that changes code, even when no PR is mentioned yet, and when reviewing a PR or branch.
---

# Quoc mode

Use with `poteto-mode`. This skill adds repo-specific gates in `workflow.md`.

## Skills this one calls

Skills live at `../<name>/SKILL.md`. Apply what fits.

Starting any agent, whether a subagent or a headless run → the first line of its kickoff is `Read <absolute path of this folder>/worker.md before anything else.`. Give the goal, done state, task, and `models.md` model choices.

- At the start of an idea or large task, and before reporting it done → **foresee** (skip for small changes).
- To set the model mode for this conversation and its future Quoc and Pstack agents, the user can invoke `$setup-quoc-mode [budget|cheap|heavy|custom]`; it does not change the active parent model.
- Before the plan of a large or risky change (data deletion, access, money, migrations, secrets, external input, concurrency, release) → **production-gaps**, loaded and run in full, never skipped or done by hand.
- Internal Jira or wiki requests on WSL → **atlassian-pal**.
- Waiting for a long command or delegated task → **long-task**.
- Choosing a design, library, or method, or building what other projects already do → **code-literature-review**.
- Giving work to a subagent or headless agent → **delegate**.
- Transferring or resuming work across agent harnesses → **harness-handoff**.
- A change to something that runs, before merge → **probe-issue**.
- Reviewing code whose behavior depends on order, timing, or environment → **implicit-state**.
- A speed, latency, throughput, memory, or cost task, or a claimed gain → **optimize-performance**.
- Before calling any change done, PR or not, and before opening or merging a PR → **real-test**: a risky change gets a tester and a separate grader.
- Any change a user can see → **ui**.
- A code, architecture, or flow change → **flow-diagram**.
- A fix that compensates for a known cause, a change to frozen behavior, a second mechanism for one item, or a second bug in your own new code → **escalate**.
- A repo with a `.bare` directory → **bare-repo-worktree**.
- Adding or changing a skill → **quoc-skill-creator**.
- Start of a task (look up known fixes), and before the real test of every PR (it records only after 3 or more failed attempts) → **session-retro**.

## Cache

Most input is cached. A new agent or idle gap starts cold, so:

- Kickoff: fixed text first (`worker.md` line, mode, model), task last. No timestamps or SHAs up top.
- Keep one model and effort per role per task, except escalation or the skill exception in `models.md`, or a new user mode; the parent never switches model mid-task.
- Prefer one agent for the whole pipeline, but the author never grades its own work; reviewer and grader stay fresh.

## Terms

- **Release**: anything other people receive, such as production, a store, or a shared installer. Ask first.
- **Best-effort PR**: a PR without a `PASS` real test covering its head. It lists what was tested, what was not, and how to test the rest. Never merge it.

## Autonomy

Run unattended once told to do the work. For only an idea or a plan, follow Intent in `foresee`. Install missing tools and fix broken environments yourself. Stop before a release, deleted data, or a force-push to a shared branch. Exhaust authorized recovery before reporting a blocker.

## Workflow

Before planning a code change or reviewing a PR, read `workflow.md` and follow its gates. Before you call a change done, start a fresh agent to test it; saying "I tested it myself" means not done.

## Report

State `merged`, `best-effort`, or `blocked`. For `merged`, include the PR, current-head review, test result, and any installation step that could not finish.
