---
name: delegate
description: Hand work to a subagent or a fresh headless agent and get a finished result back. Use before spawning any subagent, when a subagent stops or fails, and when the harness has no subagent tool.
---

# Delegate

A delegated agent knows only its brief. You see only its report. Both handoffs lose detail, so write the brief for a peer and check the result.

## When

Delegate only independent work, a side task that should not block you, or a read across many files where you need the conclusion and not the file dumps. Do a lookup or a few tool calls yourself. Once you delegate a task, do not also run it yourself.

## Brief

1. Start with `Read <absolute path>/worker.md before anything else.` when the skill you run under has a `worker.md`, for example `quoc-mode`. Otherwise start with `Read <absolute path of the skill or doc the agent must follow>`.
2. State the goal and the **done state** that ends the agent's work. Give the whole path to done, not one step of it.
3. Say what you ruled out, which files and docs to read, and the scope limit. Do not hand over your hypothesis as fact.
4. Tell the agent to message you only at its done state or when blocked, never for progress, because each message wakes you and costs a turn.
5. Name the output you want: a branch, a commit, a report, or a verdict, and its length limit. List the paths to read, and never paste file contents into the brief.

Done when the brief names the done state, the report rule, and the output.

If you cannot write a clear brief, you do not understand the task well enough to delegate it.

## Fresh agent without a subagent tool

Run a headless CLI in the worktree: `codex exec`, `claude -p`, `copilot -p`, or `opencode run`. Pass the brief on stdin or as the prompt.

## Check the result

- A report is an input to your next step, not the reply to the user. Read the diff and run the check yourself before you accept it.
- Never let an agent grade its own work. Use a fresh agent that did not write the change.
- A subagent that stops, crashes, or leaves uncommitted work: resume the same agent first. Only if it cannot, commit its work as WIP, then give a fresh agent the original brief, the branch, and its report, or finish it yourself.
- Any re-check (reviewer, tester, grader, advisor) resumes the same agent with the delta, to reuse its cache. Start a new one only when it cannot resume, and then give it the original brief plus a short summary and log paths. Fresh means not the author, not new on every round.
