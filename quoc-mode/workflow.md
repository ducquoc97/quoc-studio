# Quoc mode workflow

## Run to the end

- **Done** is one of three states. `merged`: the PR merged with a posted review and a `PASS` at its head, and the After merge steps finished. `best-effort`: the PR is open and says why no `PASS` is possible. `blocked`: progress requires a release, another irreversible action, a merge the user must make for an approved exception, or a verified external constraint no authorized recovery can resolve. "Implemented", "tests pass", and "PR opened" are not done.
- Never end a turn before done, except when `foresee` Idea waits for the user's confirmation. A returning subagent, a green test, and an open PR are inputs to the next step, not a reply to the user. Never reply "not done yet" while a step can still run.
- Delegate with the `delegate` skill. Give the agent the whole pipeline to done, or keep the remaining steps and run them in the same turn. The brief opens with the `worker.md` line from this skill and states which done state ends the agent's work.
- Keep the run going with the harness's own loop, and bound it. After 3 consecutive failures under unchanged conditions, stop repeating that approach. Before the fresh diagnosis, a work or review agent, except the merge-gate reviewer, takes the one model escalation step in `models.md`; that step does not reset this count. Use `delegate` for a fresh diagnosis when available, or diagnose directly if delegation is unavailable. Inspect the failure and assumptions, then try a materially different fix or verification route. Continue independent work and rerun the original check when the cause or conditions have changed; distinct fixes do not count as repetition. If no authorized route remains, report the evidence, attempted routes, and the exact external constraint. Never bypass a failed check or claim a `PASS` without evidence. Use the harness limit flag where one exists.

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
- Before merge, a fresh reviewer, not the author, uses the model and effort resolved for the active mode's review role by `models.md`, including its exact custom rule. The reviewer posts a PR comment whose first line is `REVIEW <head SHA> <model>`, then each finding with its fix. Fix every finding. After a findings-only fix commit, the reviewer posts a new `REVIEW` line for the new head. Any other new commit needs a full review again. A missing review or a reviewer that does not match the resolved choice blocks the merge. Only the user can approve an exception in writing on the PR. Then the agent ends as `blocked`, because the merge is the user's step, and the user merges.
- Merge only when the latest `REVIEW` comment names the current head SHA and the latest verdict comment is `PASS` for it. Without that `PASS`, never merge; continue authorized recovery and independent work before reporting a best-effort PR.

## After merge

1. Fast-forward the local `main` worktree with `git merge --ff-only`. Leave its uncommitted changes alone.
2. For changed skills or config, confirm the installed path resolves to a file that contains the merged change.
3. Confirm the task worktree is clean, then remove it and its local branch. Use `bare-repo-worktree` for a repo with a `.bare` directory.
4. Keep `~/.cache/<project>/cargo-target/`, because all worktrees share it. Delete a subdirectory only when no remaining worktree, `main` included, references its name.
