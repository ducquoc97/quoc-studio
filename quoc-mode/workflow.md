# Quoc mode workflow

## Run to the end

- **Done** is one of three states. `merged`: the PR merged with a posted review and a `PASS` covering its head, and After merge finished. `best-effort`: the PR is open and says why no `PASS` exists. `blocked`: progress needs a release, an irreversible action, a user-only merge, or an external constraint no authorized recovery resolves.
- Never end a turn before done, except when `foresee` Idea awaits confirmation. A subagent report, green test, or open PR is only an input.
- Two caps. After 3 failed attempts under unchanged conditions, a work or review agent (not the merge-gate reviewer) takes the `models.md` escalation step once, resumed if possible, tries one different route; if that fails, end `blocked`. If a failure remains after 2 fix rounds (a failed check, test, or review counts), end `blocked`, with evidence and a recommendation. Never claim an unproven `PASS`.
- Loop with the harness's own (`/goal <task>`, Copilot `--autopilot`); set its turn or cost limit.
- Before `merged`, run `gh pr view <n> --json state,headRefOid,comments`: require `MERGED`, and the last `REVIEW` and last verdict (`PASS`) naming the head, or a head `real-test` step 6 covers.

## Scale to risk

Small changes (docs, typos, one-line fixes and config, both without behavior change; never skills, AGENTS.md, gate rules) skip `foresee` and `production-gaps` and use ONE fresh verifier. Its `PASS` covers later docs or wording commits; each needs a `REVIEW`. Risky changes (data deletion, access, money, migrations, secrets, external input, concurrency, release) run `production-gaps` in full; other behavior changes keep the full process. Never scaled down: task branch, PR merge, no self-grading, a fresh verifier's real run, protected user state, stops before release, deleted data, or force-push.

## Gate order

Cheapest first.

1. **Probe**: if the goal claims an outcome, run the cheapest real-target experiment that could disprove it; if it does, end `blocked` with the numbers.
2. **Local checks**: build, lint, tests.
3. **Real test** on a committed head, after `session-retro` (it commits only when it records or drops an entry).
4. **Review**: the whole diff once, then only the delta.

## Rounds

Measured over 4 days (33 PRs, 163 review and 184 test agents): 12 PRs had 3 or more review rounds, 11 had 3 or more test rounds, and the worst had 13 reviews and 14 tests. The 2-round cap was never counted, so it never fired. Keep this table in your notes, one row per PR:

| PR | head | fix rounds | reviews | tests |
|---|---|---|---|---|

- A fix round is one fix commit after a failed review or test. At 2, call the `escalate` advisor before the next tester or reviewer. At 3, end `blocked`.
- One tester per head. Re-test only when the fix changed behavior the last test ran; re-review only the delta.
- Grade and test agents for one PR stay one pipeline (resume), not a new agent each round.

## Brief

In the envi session both design and naming agents ran on Sonnet with no advisor, and the user saw requests made before the sources were read. Before any kickoff, read the files, logs, and docs the task names and put their paths in it. A work agent's first report lists what it read; a design or naming proposal from a work agent goes to the `escalate` advisor before you build on it.

## Review

- Cover design, correctness, security (`security-check`; `security-review` agent for access, secrets, untrusted input), and regression (a test for a problem that survived two fixes) where they apply.
- **Blocker**: wrong behavior, lost or leaked data, a failed acceptance check, a contradiction, or an unproven security, access, or data-loss risk. Everything else is a `nit`.
- The reviewer lists every finding in one pass, marked `blocker` or `nit` with its fix, and says whether the fix changes behavior the test exercised. Re-check a fix with the delta under the `delegate` resume limit.

## Verify and ship

- No CI. Open the PR after `real-test`, then post the grader's verdict unedited. The PR carries the `Retro:` line, `ui` screenshots, and a `flow-diagram` diagram for flow changes.
- Before merge, a non-author reviewer (resumed counts) on the `models.md` review model posts a comment starting `REVIEW <head SHA> <model>`. Fix every blocker; list nits under Caveats. After a findings-only fix, re-check with the same reviewer if the `delegate` resume limit allows; rerun the real test only if the fix changed behavior it exercised. No matching review blocks the merge; only the user can approve an exception in writing on the PR.
- Merge only when the latest `REVIEW` and the latest `PASS` both name the current head (or a covered one).

## After merge

Make the main worktree identical to upstream `main` (except re-applied pins). Do it only there: never in a bare-repo control dir, a task branch, or a worktree with local commits.

1. `git fetch origin`, then `git merge --ff-only origin/main`. Unrelated dirty files do not block it.
2. If git refuses because local changes or untracked files overlap the incoming commits, run `git diff --stat`. If it says "Not possible to fast-forward" (local `main` diverged), report and stop.
3. Save the changes with `git stash push -u -m <unique-tag>` (never the bare form, `--autostash`, or `rebase.autoStash`: the stash stack is shared). Merge, then `git stash apply <sha>`, finding the sha with `git stash list --format='%gd %H %gs'`. On success, drop the entry by re-finding its tag.
4. If the apply conflicts, upstream wins: `git reset --hard origin/main`, keep the stash entry, and report its tag and the stash `<sha>`, and any untracked files left behind (report them, do not delete). If `flake.lock` or `nix/agent-sources.json` was in the `git diff --stat`, name the tool versions the reset downgrades and restore those pins with `git checkout <sha> -- <file>`.

Report the local `main` SHA in the final report.

Then confirm the installed skill or config path holds the change, and remove the clean task worktree and branch.
