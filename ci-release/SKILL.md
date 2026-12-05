---
name: ci-release
description: Use when adding or changing CI or release workflows, or reducing CI cold start and runner minutes.
---

# CI for releases only

Target release-only CI; preserve required checks when that conflicts. Use `../real-test/SKILL.md` for pre-merge verification, not CI, and `../optimize-performance/SKILL.md` for measurement.

## Steps

1. **Set triggers.** Inspect rulesets, merge queues, matrix jobs and required checks before changing any trigger, caller or job. Preserve required check names, sources, events and executed validation; keep new skip conditions out of required jobs and steps. Verify failures block and required checks run on merge-group commits. If checks would be stranded, preserve the workflow and protection; report the conflict. Choose one automatic signal per release path: `push` filtered to the project's release/version tag namespace or `release` with `types: [published]`. Verify release, prerelease and unrelated tags; validate versions before privileged work if the filter is insufficient. Use tag or prepublication work for building and attaching assets; `published` is for postpublication work. Avoid duplicate signals. Allow `workflow_dispatch` only when authorized actors, refs and callers are restricted to release work; otherwise disable it. Audit incoming callers to exclude ordinary commit and PR automation. Trace producers: `GITHUB_TOKEN` push and release events do not trigger workflows; dispatch is an exception. Reuse the producer's job or reusable workflow when possible. Check bulk tag pushes, workflow refs, default-branch availability and prereleases. Parse YAML with an Actions-compatible parser and inspect the complete reusable caller graph, including filters. Done when every required release has a viable run or an unresolved conflict.
2. **Measure baseline.** Use existing release runs. For each job, calculate queue from REST job `created_at` to `started_at` and setup from there to first build step; do not substitute run creation time. Record wall time and cache state. Mark missing timing unmeasured. Use billing data for billed minutes and cost; label estimates and assumptions or mark unmeasured. Done when a table lists each job and missing data.
3. **Apply levers one at a time.** Pick the biggest cost in `levers.md`. Measure locally where possible; do not trigger CI for verification. Each kept lever needs before and after numbers or an unmeasured caveat.
4. **Remeasure and gate.** Freeze the artifact comparison before optimizing: require identical output or a user-approved release-contract tolerance. Compare runs on the same runner type; report sample size and spread. Claim a gain only with evidence beyond baseline spread. Done when the gate passes and the report is written.

## Report

One table: job, cold-start time, wall time, billed minutes and cost, before and after. Then a `Caveats` line for anything not measured or any matrix cut.
