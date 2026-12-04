---
name: harness-handoff
description: Transfer unfinished main and subagent work between agent harnesses, or resume from such a handoff in the original worktrees.
---

# Harness handoff

Use this skill for both producing and receiving a handoff. A handoff transfers evidence and instructions; it cannot transfer a live agent's memory or process to another harness.

## Capture

1. Identify the active main request and all known child agents, including nested children. Inspect available session history, agent status and reports; ask the source harness for missing information when possible. Distinguish observed facts from unknowns. Done when every discoverable agent has an entry or the gap is explicit.
2. Record the original user request, later corrections, constraints, acceptance checks, decisions, completed work, open questions, and the exact next action. For each agent record its task, parent, harness and session ID, status, last evidence, result or partial work, blockers, and next action. Capture running processes and external operations that may still change state. Do not include secrets. Done when another agent can act without inventing missing context.
3. Record each repository's absolute worktree path, repository identity, branch, HEAD, dirty and untracked files, and relevant diff or artifact locations. Preserve uncommitted work in place. Record where each agent worked and dependencies between tasks. Done when each task maps to its actual workspace or is marked unknown.
4. Write a dated Markdown handoff in a private file accessible to the receiving harness, outside tracked files by default, with permissions restricted to the user. Include only necessary excerpts from transcripts. Include the source harness, session ID, timestamp and evidence locations. Output its absolute path and a short pickup prompt naming this skill and the handoff. Done when the file can be read by the receiving harness.

## Resume

1. Read the handoff and applicable repository instructions. Reconcile it with current agent/process status, `git worktree list`, branch, HEAD and dirty files. Treat the handoff as a snapshot, not current truth. Confirm the source main agent has stopped, paused, or explicitly relinquished ownership before continuing its work; if unknown, block that work and continue independent tasks. Reuse each recorded worktree if its identity matches; preserve all existing changes. If missing or ambiguous, locate it from repository and branch evidence, or ask before choosing. Do not create a replacement or overwrite work while its location is uncertain. Done when the workspace and ownership of each unfinished task are verified.
2. For each unfinished child, check whether it is still running. Collect a live agent's result instead of duplicating its work. Resume it in its original harness if supported. Start a fresh worker with the original task, constraints, evidence and worktree only after confirming the old agent has stopped. If its status is unknown, mark that task blocked and continue independent work. Follow [delegate](../delegate/SKILL.md) for worker briefs and result checks; start each brief with `Read <absolute path to this skill>/worker.md before anything else.` When quoc-mode also applies, use its required opening line first and put `Read <absolute path to this skill>/worker.md.` on the next line. Avoid concurrent writers in the same files. If a child is blocked, continue independent children and record the blocker. Done when each child is complete, still running under observation, or explicitly blocked.
3. Incorporate and verify child results and resolve their dependencies. Then continue the main task from its recorded next action, honoring the latest user request and acceptance checks. Continue independent main work if a child is blocked, without claiming completion. Done when the original task is verified complete or a concrete blocker remains.
4. Report the outcome, worktrees reused, unfinished or blocked work, and evidence. Update the handoff if work remains so another harness can resume without repeating completed work.
