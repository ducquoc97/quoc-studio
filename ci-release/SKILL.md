---
name: ci-release
description: Use when adding or changing CI or release workflows, or reducing CI cold start and runner minutes.
---

# CI for releases only

CI never runs for ordinary commits or pull requests. Verification before merge is `real-test` (`../real-test/SKILL.md`), as `../quoc-mode/workflow.md` says: do not use CI for it. Use `../optimize-performance/SKILL.md` for the measuring loop.

## Steps

1. **Set the triggers.** Inspect branch rulesets and merge queues first; if removing a PR trigger strands a required check, preserve the protection and workflow and report the unresolved conflict. Allow `workflow_dispatch` and choose one automatic signal per release path: a `push` filtered to release or version tags (for example `v*`), or `release` with `types: [published]`. Remove other PR and branch-push triggers; avoid overlapping signals for the same release work. Trace producers and consumers: automatic push and release events made with `GITHUB_TOKEN` do not start another workflow, while dispatch is an exception. Reuse the producing workflow's job or reusable workflow where possible. Check bulk tag pushes, ref and default-branch workflow availability, prereleases, and who can dispatch; do not call automated dispatch manual. Preserve required releases. Parse YAML with a GitHub Actions-compatible parser and inspect the full caller graph, including reusable workflows; check shorthand, arrays, mappings and filters. Done when every release path has one viable run or an unresolved path is reported.
2. **Measure the baseline.** From existing release or dispatch runs, record run and job timing. For each job use REST job `created_at` to its first build step for cold start; do not substitute run creation time. Mark unavailable job timing unmeasured. Obtain billed minutes and cost from available billing data; otherwise label estimates and assumptions, or mark them unmeasured. Done when one table lists the available baseline for each job and identifies missing data.
3. **Apply levers one at a time.** Take the biggest cost first and pick rows from the table below. Measure locally where possible; do not trigger CI for verification. Done when each kept lever has a before and after number or an unmeasured caveat.
4. **Remeasure and gate.** Before optimizing, freeze the release artifact comparison and correctness gate: require identical output or a user-approved tolerance for the release contract. Compare available runs on the same runner type and report sample size and spread. Do not claim a gain without evidence beyond the baseline spread. Done when the gate passes and the report is written.

## Levers

| Lever | How | Watch for |
|---|---|---|
| Cache keys | Key on lockfile hash, add a restore-keys fallback, one cache per toolchain | Verify reachable hits: tag cache scope can prevent reuse |
| Cancel superseded runs | Group by workflow and ref, or shared publish target when workflows publish to the same target | Use only when the release contract tolerates replacement, queue overflow and enqueue order; otherwise preserve releases and report unresolved recovery |
| Path filters | Only for dispatch inputs or reusable jobs that skip unchanged parts | Tags ignore path filters |
| Minimal matrix | Keep only the OS and versions the release ships | Name every cut target in the report |
| Prebuilt toolchain or container | Image with compilers and tools baked in, pinned by digest | Image pull time can exceed install time |
| Timeouts | `timeout-minutes` on every job, about 2 times the median | A hung job otherwise bills for hours |
| Shallow checkout | `fetch-depth: 1` unless the build reads history | Version tools often read tags |
| Pin actions | By commit SHA, with least-privilege `permissions` | Unpinned actions can change under you |

## Report

One table: job, cold-start time, wall time, billed minutes and cost, before and after. Then a `Caveats` line for anything not measured or any matrix cut.
