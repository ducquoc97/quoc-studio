---
name: ci-release
description: Use when adding or changing CI or release workflows, or cutting CI cold start and runner minutes. CI runs only for release tags or manual dispatch.
---

# CI for releases only

CI never runs for ordinary commits or pull requests. Verification before merge is `real-test` (`../real-test/SKILL.md`), as `../quoc-mode/workflow.md` says: do not use CI for it. Use `../optimize-performance/SKILL.md` for the measuring loop.

## Steps

1. **Set the triggers.** Allow only `push` of a release or version tag (for example `v*`) and `workflow_dispatch`. Remove `pull_request` and branch `push` triggers. Done when no workflow file has any other trigger, shown by a grep of the `on:` blocks.
2. **Measure the baseline.** From recent runs of the release or dispatch workflow, record cold-start time (queue to first build step), wall time, billed runner minutes and cost. Use `gh run list --json` and `gh run view --json` with `--jq` to keep output small. With fewer than 5 runs, trigger the missing runs by manual dispatch. Done when one table lists the baseline for each job.
3. **Apply levers one at a time.** Take the biggest cost first and pick rows from the table below. Change one thing, then dispatch a run. Done when each kept lever has a before and after number.
4. **Remeasure and gate.** Compare at least 5 runs each of before and after, on the same runner type. The gate is that the release artifact is identical or passes the same checks. Revert a lever that does not beat the baseline spread. Done when the report is written.

## Levers

| Lever | How | Watch for |
|---|---|---|
| Cache keys | Key on lockfile hash, add a restore-keys fallback, one cache per toolchain | A key that changes every run never hits |
| Cancel superseded runs | `concurrency` group per tag or ref | Do not cancel a running release |
| Path filters | Only for dispatch inputs or reusable jobs that skip unchanged parts | Tags ignore path filters |
| Minimal matrix | Keep only the OS and versions the release ships | Name every cut target in the report |
| Prebuilt toolchain or container | Image with compilers and tools baked in, pinned by digest | Image pull time can exceed install time |
| Timeouts | `timeout-minutes` on every job, about 2 times the median | A hung job otherwise bills for hours |
| Shallow checkout | `fetch-depth: 1` unless the build reads history | Version tools often read tags |
| Pin actions | By commit SHA, with least-privilege `permissions` | Unpinned actions can change under you |

## Report

One table: job, cold-start time, wall time, billed minutes and cost, before and after. Then a `Caveats` line for anything not measured or any matrix cut.
