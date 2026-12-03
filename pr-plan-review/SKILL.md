---
name: pr-plan-review
description: The user's gates for every code change, from plan to merge, including production gaps and evidence from reference projects. Use at the start of any task that changes code, even when no PR is mentioned yet, and when reviewing a PR or branch.
---

# PR plan and review

Use with `poteto-mode`. This skill adds only the gates below.

## Terms

- **Real test**: run the changed app or process on the user's own machine. It needs no approval.
- **Release**: anything other people receive, such as production, a store, or a shared installer. Ask first.
- **Best-effort PR**: a PR without a full real test. It lists what was tested, what was not, and how to test the rest. Never merge it.

## Autonomy

Run unattended. Install missing tools and fix broken environments yourself. Stop only before a release.

## Before the plan

Read the request, domain docs, and existing implementation. State the intended user outcome, known constraints, and assumptions.

### Production gaps

For feature and behavior changes, anticipate requirements the user has not covered. Trace the user flow through failure and recovery. Check only relevant concerns:

- Access and data: permissions, tenant isolation, privacy, retention, and data integrity.
- Failure and load: timeouts, retries, duplicate or concurrent actions, partial failure, dependency outages, resource limits, and cost.
- Operation and release: useful errors, observability, compatibility, migrations, rollout, rollback, and recovery of persisted data.

For each material gap, record a concrete failure scenario, its user impact, a proposed response, and an observable acceptance check. Separate required safeguards from optional improvements and deferred work. Explain why a safeguard is required for the requested outcome. Mark uncertain requirements as assumptions, not user requests.

Resolve reversible technical choices using repo conventions and evidence. Ask only when an unresolved product, data, cost, or compatibility decision materially changes the outcome. Continue independent work while waiting. Keep speculative scale and unrelated features out of the implementation. For docs or mechanical changes, mark this scan `n/a` with a reason.

### Reference projects

Research references when introducing an unfamiliar capability, choosing a consequential design, or finding a production gap the repo does not already address. Otherwise use the repo's established pattern and explain why external research adds no value.

- Search GitHub and primary sources for projects that solve the same problem under comparable constraints. Prefer a small, relevant set.
- Check maintenance and release history, documented production use, adoption, and handling of relevant bugs or incidents. Record sources and dates for claims about operating history, users, or revenue. Mark undisclosed figures as unknown. Stars, age, and company revenue alone do not establish implementation quality.
- Inspect the relevant source, tests, and design or operational docs. Cite the exact code at a commit and the supporting primary sources. Explain which failure the pattern handles, why it fits this repo, and where its assumptions differ.
- Record the decision the reference changes, including rejected alternatives and tradeoffs. Adapt the smallest useful pattern. Check license compatibility before copying code or adding a dependency.
- Stop when evidence is sufficient for the decision. If no suitable reference is found or access fails, state the search limits and remaining uncertainty. Continue with a justified local design and verification plan when safe. Never invent evidence.

The plan is ready when each material production gap has a proposed response or an explicit unresolved decision, and acceptance checks cover the selected behavior. Include reference-backed design decisions, or explain why research was skipped or inconclusive and how the local design will be verified. Surface unresolved decisions before implementing the work that depends on them. Carry these checks into review and verification.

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
- Skip the app build for docs, tests, or dev scripts.
- A fresh subagent runs the real test and posts `PASS` or `FAIL` with evidence (commands, output, logs, and a screenshot for UI changes).
- On `PASS`, open the PR and merge it. Otherwise, open a best-effort PR and move on.
- For a cross-OS app (Tauri, Electron, Flutter), read `cross-os.md`.
- For any change a user can see (app, web, or TUI), read `ui.md`.

## After merge

1. Fast-forward the local `main` worktree with `git merge --ff-only`. Leave its uncommitted changes alone.
2. Confirm the task worktree is clean, then remove it and its local branch. Use `bare-repo-worktree` for a repo with a `.bare` directory.
3. Keep `~/.cache/<project>/cargo-target/`, because all worktrees share it. Delete a subdirectory only when no remaining worktree, `main` included, references its name.
