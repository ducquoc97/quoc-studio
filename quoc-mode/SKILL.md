---
name: quoc-mode
description: Plan and review code changes with production gap discovery, reference projects, and verification through merge. Use at the start of any task that changes code, even when no PR is mentioned yet, and when reviewing a PR or branch.
---

# Quoc mode

Use with `poteto-mode`. This skill adds only the gates below.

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

## Terms

- **Real test**: defined in the `real-test` skill.
- **Release**: anything other people receive, such as production, a store, or a shared installer. Ask first.
- **Best-effort PR**: a PR without a `PASS` real test at its head. It lists what was tested, what was not, and how to test the rest. Never merge it.

## Autonomy

Run unattended once the user said to do the work. When they only shared an idea or asked for a plan, follow Intent in `foresee`. Install missing tools and fix broken environments yourself. Stop before a release, deleted data, or a force-push to a shared branch. Exhaust independent authorized work and the recovery steps below before reporting a blocker.

## Run to the end

- **Done** is one of three states. `merged`: the PR merged with a posted review and a `PASS` at its head, and the After merge steps finished. `best-effort`: the PR is open and says why no `PASS` is possible. `blocked`: progress requires a release, another irreversible action, a merge the user must make for an approved exception, or a verified external constraint no authorized recovery can resolve. "Implemented", "tests pass", and "PR opened" are not done.
- Never end a turn before done, except when `foresee` Idea waits for the user's confirmation. A returning subagent, a green test, and an open PR are inputs to the next step, not a reply to the user. Never reply "not done yet" while a step can still run.
- Delegate with the `delegate` skill. Give the agent the whole pipeline to done, or keep the remaining steps and run them in the same turn. The brief opens with the `worker.md` line from this skill and states which done state ends the agent's work.
- Keep the run going with the harness's own loop, and bound it. After 3 consecutive failures under unchanged conditions, stop repeating that approach. Use `delegate` for a fresh diagnosis when available, or diagnose directly if delegation is unavailable. Inspect the failure and assumptions, then try a materially different fix or verification route. Continue independent work and rerun the original check when the cause or conditions have changed; distinct fixes do not count as repetition. If no authorized route remains, report the evidence, attempted routes, and the exact external constraint. Never bypass a failed check or claim a `PASS` without evidence. Use the harness limit flag where one exists.

  | Harness | Loop | Bound |
  |---|---|---|
  | Codex | `/goal <task>` | the 3-attempt approach cap |
  | Claude Code | `/goal <task>` (use `/loop` only for polling something external) | the 3-attempt approach cap |
  | Copilot | `--autopilot` | `--max-autopilot-continues 10` and `--max-ai-credits <n>`, plus the 3-attempt approach cap |
  | Other | its own loop, if any | its turn or cost limit, plus the 3-attempt approach cap |

- Before you report `merged`, run `gh pr view <n> --json state,headRefOid,comments`. Report `merged` only when `state` is `MERGED`, the last `REVIEW` comment's SHA (`gh` lists oldest first, so latest means last) is a prefix of `headRefOid`, and the latest comment starting `PASS` or `FAIL` is `PASS` with such a SHA. Otherwise the next step is not done: fix it, or end as `best-effort` or `blocked`.

## Before the plan

Use the `production-gaps` skill. The plan is ready when each material gap has a safeguard or an explicit unresolved decision. Carry selected safeguards and acceptance checks into review and verification.

## Review passes

In the plan, list each pass, or mark it `n/a: <reason>`. Fix every finding.

1. **Architecture**: split overloaded files and modules, remove module hell, and keep features easy to add, change, and remove.
2. **Simplify**: use a library instead of handwritten code, such as `to_csv` instead of a custom CSV writer. Delete tests and scripts that no longer guard anything.
3. **Correctness**: check for bugs, edge cases, and best practices.
4. **Implicit state**: use the `implicit-state` skill on every changed function.
5. **Probe**: use the `probe-issue` skill on every change to something that runs.
6. **Performance**: use the `optimize-performance` skill when the change claims a gain or the task is about speed, latency, throughput, memory, or cost.
7. **Security**: run the `security-review` agent.
8. **Regression**: when a problem survived two fix attempts, add a test for it and report the problem and the test.

## Verify and ship

- Before the real test, apply `session-retro`, so its commit lands before the head is tested and reviewed. The PR body carries its `Retro:` line.
- Do not use CI. Every session runs the `real-test` skill before it opens or merges a PR.
- For any change a user can see (app, web, or TUI), also use the `ui` skill.
- Open the PR only after the real test, then post the grader's verdict unedited as a PR comment, in the format `real-test` defines.
- Before merge, a fresh reviewer, not the author, on the heaviest model the harness offers (Opus on Claude Code, Sol or Astra on Codex) reviews the PR. It posts a PR comment whose first line is `REVIEW <head SHA> <model>`, then each finding with its fix. Fix every finding. After a findings-only fix commit, the reviewer posts a new `REVIEW` line for the new head. Any other new commit needs a full review again. No review, or a lighter model, blocks the merge. Only the user can approve an exception, in writing on the PR. Then the agent ends as `blocked`, because the merge is the user's step, and the user merges.
- Merge only when the latest `REVIEW` comment names the current head SHA and the latest verdict comment is `PASS` for it. Without that `PASS`, never merge; continue authorized recovery and independent work before reporting a best-effort PR.

## After merge

1. Fast-forward the local `main` worktree with `git merge --ff-only`. Leave its uncommitted changes alone.
2. For changed skills or config, confirm the installed path resolves to a file that contains the merged change.
3. Confirm the task worktree is clean, then remove it and its local branch. Use `bare-repo-worktree` for a repo with a `.bare` directory.
4. Keep `~/.cache/<project>/cargo-target/`, because all worktrees share it. Delete a subdirectory only when no remaining worktree, `main` included, references its name.
