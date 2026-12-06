# Quoc mode workflow

## Run to the end

- **Done** is one of three states. `merged`: the PR merged with a posted review and a `PASS` covering its head, and the After merge steps finished. `best-effort`: the PR is open and says why no `PASS` is possible. `blocked`: progress requires a release, another irreversible action, a merge the user must make for an approved exception, or a verified external constraint no authorized recovery can resolve. "Implemented", "tests pass", and "PR opened" are not done.
- Never end a turn before done, except when `foresee` Idea waits for the user's confirmation. A returning subagent, a green test, and an open PR are inputs to the next step, not a reply to the user. Never reply "not done yet" while a step can still run.
- Delegate with the `delegate` skill. Give the agent the whole pipeline to done, or keep the remaining steps and run them in the same turn. The brief opens with the `worker.md` line from this skill and states which done state ends the agent's work.
- Keep the run going with the harness's own loop, and bound it. After 3 consecutive failures under unchanged conditions, stop repeating that approach. Before the fresh diagnosis, a work or review agent, except the merge-gate reviewer, takes the one model escalation step in `models.md`; that step does not reset this count. Use `delegate` for a fresh diagnosis when available, or diagnose directly if delegation is unavailable. Inspect the failure and assumptions, then try a materially different fix or verification route. Continue independent work and rerun the original check when the cause or conditions have changed; a distinct fix still counts as repetition when the same acceptance check fails again after it. If no authorized route remains, report the evidence, attempted routes, and the exact external constraint. Never bypass a failed check or claim a `PASS` without evidence. Use the harness limit flag where one exists.

  | Harness | Loop | Bound |
  |---|---|---|
  | Codex | `/goal <task>` | the 3-attempt approach cap |
  | Claude Code | `/goal <task>` (use `/loop` only for polling something external) | the 3-attempt approach cap |
  | Copilot | `--autopilot` | `--max-autopilot-continues 10` and `--max-ai-credits <n>`, plus the 3-attempt approach cap |
  | Other | its own loop, if any | its turn or cost limit, plus the 3-attempt approach cap |

- Before you report `merged`, run `gh pr view <n> --json state,headRefOid,comments`. Report `merged` only when `state` is `MERGED`, the last `REVIEW` comment's SHA (`gh` lists oldest first, so latest means last) is a prefix of `headRefOid`, and the latest comment starting `PASS` or `FAIL` is `PASS` with such a SHA (or, for a small change, an earlier head its `PASS` covers). Otherwise the next step is not done: fix it, or end as `best-effort` or `blocked`.

## Scale to risk

Small changes (docs, typos, one-line fixes that do not change behavior, and config that does not change behavior; never skills, AGENTS.md, gate rules, or behavior-changing config) skip `foresee` and `production-gaps`, and use ONE fresh verifier that runs the artifact and judges it (not the author) instead of a tester plus a grader (`real-test` has the model choice and details). For a small change only, a `PASS` also covers later findings-only fix commits that touch only docs, comments, or wording (see `real-test` step 6); the PR says so, and the reviewer still posts a `REVIEW` for the new head. Risky changes always run `production-gaps` in full (list each gap with scenario, safeguard, and acceptance check; never "lightly") and the full process with tester plus grader, never the small path: data deletion, access and permissions, money, migrations, secrets, external input, concurrency, release. Other behavior changes are large and keep the full process too. The hard gates never scale down: task branch, PR merge, no self-grading, a real run by a fresh verifier even when no PR exists, protected user state, and a stop before release, deleted data, or force-push.

## Before the plan

For a large or risky change, use the `production-gaps` skill. The plan is ready when each material gap has a safeguard or an explicit unresolved decision. Carry selected safeguards and acceptance checks into review and verification.

## Gate order

Run the cheapest gate first and review last. A gate passes before the next starts, so a late finding never wastes an earlier expensive run.

1. **Probe**: when the goal claims an outcome (faster, smaller, works on a target) or rests on an unproven approach, first run the cheapest experiment on the real target that could disprove it. If the numbers disprove the goal, stop and end as `blocked` with them, and ask the user.
2. **Local checks**: build, lint, and the repo's own tests.
3. **Real test**: `real-test`, on a committed head.
4. **Review**: the reviewer reads the whole diff once, then only the delta since the last reviewed head.

## Review passes

List only the passes that apply to the change. Do not write n/a for the others. Passes 1, 2, 4, and 5 run at gate 4, after the real test; pass 3 is gates 1 and 3. Fix every `blocker` (see Review rounds).

1. **Design**: split overloaded files and modules, keep features easy to add, change, and remove. Use a library instead of handwritten code. Delete tests and scripts that no longer guard anything.
2. **Correctness**: bugs, edge cases, and best practices. Use `implicit-state` on changed functions when behavior depends on order, timing, or environment.
3. **Probe and real test**: run the changed artifact with `probe-issue` for anything that runs. The real test covers this; do not run the same check twice. Use `optimize-performance` when the change claims a gain.
4. **Security**: use `security-check` for auth, permissions, external input, secrets, dependencies, CI, or agents; run the `security-review` agent when the change touches access, secrets, or untrusted input.
5. **Regression**: when a problem survived two fix attempts, add a test for it and report the problem and the test.

## Review rounds

- **Blocker**: wrong or broken behavior, lost or leaked data, a failed acceptance check, or a contradiction a reader cannot resolve. Any unproven security, secret, access, or data-loss risk is also a `blocker`. Other edge cases with no shown failure, style points, and wording preferences are `nit`.
- The reviewer lists every finding in one pass; later rounds report only findings in the fix diff. Allow at most 2 fix rounds per PR, counting a failed local check, real test, or review each as a round. Send each re-check to the same reviewer by resuming it, and start a new reviewer only if it cannot resume. If blockers remain after round 2, stop spawning agents and end as `blocked` with the open blockers and a recommendation for the user.

## Verify and ship

- Before the real test, apply `session-retro`, so its commit lands before the head is tested and reviewed. The PR body carries its `Retro:` line.
- Do not use CI. Every session runs the `real-test` skill before it opens or merges a PR.
- For any change a user can see (app, web, or TUI), also use the `ui` skill. Its Evidence rules in `testing.md` set the PR screenshots and their hosting; give the grader the links before the real test.
- For a code, architecture, or flow change, the PR body carries a mermaid flow diagram of the changed flow, drawn with the `flow-diagram` skill and derived from the code; give the grader the diagram before the real test so it checks it matches. Docs, config, and other non-flow changes add none.
- Open the PR only after the real test, then post the grader's verdict unedited as a PR comment, in the format `real-test` defines.
- Before merge, a fresh reviewer, meaning not the author (a reviewer resumed for a delta stays fresh), uses the review role's model and effort as resolved by `models.md`, including its skill exception and exact custom rule. The reviewer posts a PR comment whose first line is `REVIEW <head SHA> <model>`, then every finding in one pass, each marked `blocker` or `nit`, with its fix, and states whether each fix changes behavior the test exercised. Fix every blocker; list each nit under Caveats in the PR. After a fix commit that only addresses findings, rerun the reviewer for the new head; rerun the real test only if the fix changes behavior it exercised (`real-test` step 6). Rounds are capped in Review rounds. Any other new commit needs a new `REVIEW` for its head, by the same reviewer on the delta; a reviewer that cannot resume reads the whole diff. A missing review or a reviewer that does not match the resolved choice blocks the merge. Only the user can approve an exception in writing on the PR. Then the agent ends as `blocked`, because the merge is the user's step, and the user merges.
- Merge only when the latest `REVIEW` comment names the current head SHA and the latest verdict comment is `PASS` for it (or for an earlier head that `real-test` step 6 lets it cover). Without that `PASS`, never merge; continue authorized recovery and independent work before reporting a best-effort PR.

## After merge

1. Fast-forward the local `main` worktree with `git merge --ff-only`. Leave its uncommitted changes alone.
2. For changed skills or config, confirm the installed path resolves to a file that contains the merged change.
3. Confirm the task worktree is clean, then remove it and its local branch. Use `bare-repo-worktree` for a repo with a `.bare` directory.
4. Keep `~/.cache/<project>/cargo-target/`, because all worktrees share it. Delete a subdirectory only when no remaining worktree, `main` included, references its name.
