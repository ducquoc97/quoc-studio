---
name: quoc-mode
description: Plan and review code changes with production gap discovery, reference projects, and verification through merge. Use at the start of any task that changes code, even when no PR is mentioned yet, and when reviewing a PR or branch.
---

# Quoc mode

Use with `poteto-mode`. This skill adds repo-specific gates in `workflow.md`.

## Skills this one calls

Each skill stands alone. Sibling skills live at `../<name>/SKILL.md` from this file. Read a skill in full before you apply it. In your final report, name each skill that shaped a decision and the choice it changed. Name only skills you read this session.

Starting any agent, whether a subagent or a headless run → the first line of its kickoff is `Read <absolute path of this folder>/worker.md before anything else.`. Give the goal, done state, task, and model choices from `models.md` in this folder. Pick the agent's model and effort from those choices.

- At the start of any task, plan, or design, and before reporting done → **foresee**.
- To set the model mode for this conversation and its future Quoc and Pstack agents, the user can invoke `$setup-quoc-mode [budget|cheap|heavy|custom]`; it does not change the active parent model.
- Before the plan → **production-gaps**.
- Internal Jira or wiki requests on WSL → **atlassian-pal**.
- Choosing a design, library, or method, or building what other projects already do → **code-literature-review**.
- Giving work to a subagent or headless agent → **delegate**.
- Waiting for a long command or delegated task → **long-task** ([skill](../long-task/SKILL.md)).
- Transferring or resuming work across agent harnesses → **harness-handoff** ([skill](../harness-handoff/SKILL.md)).
- A change to something that runs, before merge → **probe-issue**.
- Reviewing code before merge → **implicit-state**.
- A speed, latency, throughput, memory, or cost task, or a claimed gain → **optimize-performance**.
- Before opening or merging a PR → **real-test**.
- Any change a user can see → **ui**.
- A fix that compensates for a known cause, or a change to frozen behavior → **escalate**.
- A repo with a `.bare` directory → **bare-repo-worktree**.
- Adding or changing a skill → **quoc-skill-creator**.
- Start of a task (look up known fixes), and before the real test of every PR (it records only after 3 or more failed attempts) → **session-retro**.

## Cache

Most input is cached (usage fields `cache_read_input_tokens`, Codex `cached_input_tokens`). A new agent or an idle gap starts cold, so:

- Kickoff: fixed text first (`worker.md` line, mode, model), task last. No timestamps or SHAs up top.
- Keep one model and effort per role per task, except the escalation step in `models.md` or a new user mode; the parent never switches its own model mid-task.
- Prefer one agent for the whole pipeline over many short ones, but the author never grades its own work, and the reviewer and grader stay fresh.

## Terms

- **Real test**: defined in the `real-test` skill.
- **Release**: anything other people receive, such as production, a store, or a shared installer. Ask first.
- **Best-effort PR**: a PR without a `PASS` real test at its head. It lists what was tested, what was not, and how to test the rest. Never merge it.

## Autonomy

Run unattended once the user said to do the work. When they only shared an idea or asked for a plan, follow Intent in `foresee`. Install missing tools and fix broken environments yourself. Stop before a release, deleted data, or a force-push to a shared branch. Exhaust independent authorized work and the recovery steps below before reporting a blocker.

## Workflow

Before planning a code change or reviewing a PR, read `workflow.md` and follow its planning, review, verification, merge, and cleanup gates.

## Report

State `merged`, `best-effort`, or `blocked`. For `merged`, include the PR, current-head review, test result, and any installation step that could not finish.
