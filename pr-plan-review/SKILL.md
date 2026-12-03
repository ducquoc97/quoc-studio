---
name: pr-plan-review
description: Plan and review code changes with production gap discovery, reference projects, and verification through merge. Use at the start of any task that changes code, even when no PR is mentioned yet, and when reviewing a PR or branch.
---

# PR plan and review

Use with `poteto-mode`. This skill adds only the gates below.

## Terms

- **Real test**: run the changed app or process on the user's own machine, using the artifact the user actually runs. For skills and config, load the same files the agent or app loads. If they link to the main checkout, point the agent or app at the branch copy before merge. For docs, read the changed text where the user sees it, such as rendered Markdown. It needs no approval.
- **Release**: anything other people receive, such as production, a store, or a shared installer. Ask first.
- **Best-effort PR**: a PR without a `PASS` real test at its head. It lists what was tested, what was not, and how to test the rest. Never merge it.

## Autonomy

Run unattended. Install missing tools and fix broken environments yourself. Stop only before a release.

## Run to the end

- **Done** is one of three states. `merged`: the PR merged with a `PASS` at its head, and the After merge steps finished. `best-effort`: the PR is open and says why no `PASS` is possible. `blocked`: the next step is a release or another irreversible action. "Implemented", "tests pass", and "PR opened" are not done.
- Never end a turn before done. A returning subagent, a green test, and an open PR are inputs to the next step, not a reply to the user.
- A subagent that stops, crashes, or leaves uncommitted work is not a stop either. Commit its work as WIP on its branch, then hand the rest to a fresh agent with the original brief, the branch, and its report, or finish it yourself. Never reply with "not done yet" while a step can still run.
- When you delegate, give the agent the whole pipeline to done, or keep the remaining steps and run them in the same turn. The brief starts with `Read <absolute path of this file>`, then states the goal and which done state ends the agent's work.
- An agent without a subagent tool, such as Codex in some harnesses, gets a fresh tester and grader by running a headless CLI in the worktree: `codex exec`, `claude -p`, `copilot -p`, or `opencode run`.
- When the harness has no `/goal` or `/loop`, or the work may outlive one turn, start it with `run-to-done.sh --agent codex --brief task.md --dir <repo>` from this folder. It reruns a fresh headless agent from a progress log until the status is done. It accepts `merged` only when GitHub shows a merged PR in that repo whose latest verdict comment is `PASS` for its head SHA. Resume a stopped run with `--state <dir>`.

## Before the plan

Read the request, domain docs, and existing code. State the user outcome, constraints, and assumptions.

- **Production gaps**: trace the user flow through relevant failures in access, privacy, data integrity, timeouts, retries, duplicate or concurrent actions, partial failure, load, cost, dependencies, observability, migration, rollout, rollback, and recovery. For each material gap, give a failure scenario, user impact, proposed safeguard, and acceptance check. Separate required safeguards from optional or deferred work. For docs and mechanical edits, mark `n/a: <reason>`.
- **References**: research unfamiliar capabilities or consequential designs the repo does not already address. Find comparable GitHub projects. Inspect relevant source, tests, and operational docs. Cite code at a commit and explain what decision it changes, rejected alternatives, tradeoffs, and fit with this repo. Adapt the smallest useful pattern. Check licenses before reuse.
- **Evidence**: favor maintained projects with documented production use and relevant incident history. Source and date claims about longevity, users, or revenue; mark unavailable facts unknown. Stars and business success alone do not prove code quality. Stop when the decision has enough evidence. If research is skipped or inconclusive, explain why and how to verify the local design. Never invent evidence.
- **Scope**: resolve reversible choices yourself. Surface material product, data, cost, or compatibility decisions before implementing dependent work. Continue independent work. Treat inferred requirements as assumptions and keep speculative features out of scope.

The plan is ready when each material gap has a safeguard or an explicit unresolved decision. Carry selected safeguards and acceptance checks into review and verification.

## Review passes

In the plan, list each pass, or mark it `n/a: <reason>`. Fix every finding.

1. **Architecture**: split overloaded files and modules, remove module hell, and keep features easy to add, change, and remove.
2. **Simplify**: use a library instead of handwritten code, such as `to_csv` instead of a custom CSV writer. Delete tests and scripts that no longer guard anything.
3. **Correctness**: check for bugs, edge cases, and best practices.
4. **Performance**: measure before you claim a gain.
5. **Security**: run the `security-review` agent.
6. **Regression**: when a problem survived two fix attempts, add a test for it and report the problem and the test.

## Verify and ship

- Do not use CI. Unit tests alone are not a real test.
- Every session runs a real test before it opens or merges a PR. This includes docs, skills, config, and one-line changes. Skipping the app build for docs, tests, or dev scripts never skips the real test.
- A fresh subagent that did not write the change runs the real test. A second fresh subagent grades the result against the acceptance checks, or the stated outcome when there are none. Never let an agent grade its own work.
- Open the PR only after the real test, then the session posts the grader's verdict unedited as a PR comment. Its first line is `PASS <tested head SHA>` or `FAIL <tested head SHA>`, followed by the evidence (commands, output, logs, and a screenshot for UI changes).
- Merge only when the latest verdict comment is `PASS` for the current head SHA. After any new commit, rerun the real test and grading. Without that `PASS`, the PR is best-effort: never merge it, and move on.
- For a cross-OS app (Tauri, Electron, Flutter), read `cross-os.md`.
- For any change a user can see (app, web, or TUI), use the `ui` skill.

## After merge

1. Fast-forward the local `main` worktree with `git merge --ff-only`. Leave its uncommitted changes alone.
2. For changed skills or config, confirm the installed path resolves to a file that contains the merged change.
3. Confirm the task worktree is clean, then remove it and its local branch. Use `bare-repo-worktree` for a repo with a `.bare` directory.
4. Keep `~/.cache/<project>/cargo-target/`, because all worktrees share it. Delete a subdirectory only when no remaining worktree, `main` included, references its name.
