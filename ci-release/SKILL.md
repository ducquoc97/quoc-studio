---
name: ci-release
description: Use when changing or optimizing optional release workflows and their CI costs.
---

# CI for releases only

Target release-only CI; preserve required checks when that conflicts. Use `../real-test/SKILL.md` for pre-merge verification, not CI, and `../optimize-performance/SKILL.md` for measurement.

## Steps

1. **Freeze and scope.** Before edits, derive and record artifact inventory, hashes or user-approved tolerance, destination, visibility, event types, producers, approvals and recovery paths from existing configuration and history; measure baseline timing in step 2 before edits too. Inspect rulesets, merge queues, matrix jobs and required checks. Preserve check names, sources, events, executed validation and its transitive dependencies, reusable callers, workflow filters and concurrency, matrix and timeouts. Verify failures block and checks run on required merge-group commits. Scope all edits and levers to independent optional release work; never gate required validation or its dependencies. If required settings, caller graph or recovery are unknown, or checks would be stranded, preserve the affected workflow and report the conflict.
2. **Measure baseline.** Use existing release runs. For each job, calculate queue from REST job `created_at` to `started_at` and setup from there to first build step; do not substitute run creation time. Record job wall time, cold or warm cache state, and end-to-end elapsed time from producer start to verified artifact availability. Mark missing timing unmeasured. Use billing data for billed minutes and cost; label estimates and assumptions or mark unmeasured. Done when a table lists each job and missing data.
3. **Set triggers.** Choose one automatic signal per optional release action while preserving producers and recovery: `push` filtered to the project's release/version tags or `release` with `types: [published]`. Verify release, prerelease and unrelated tags. For a new-release tag push, check creation and not deletion, test creation, deletion and retarget, and preserve authorized recovery including retarget where policy requires. Before write permissions or secrets, verify the existing authorized producer, actor, immutable event source and workflow provenance; a tag match alone is insufficient. Use tag or prepublication work for assets required at publication; preserve authorized postpublication asset delivery. Avoid duplicate signals. Add `workflow_dispatch` only when authorized actors, refs and callers are restricted to release work; preserve existing approved recovery routes and report unresolved conflicts. Exclude ordinary commit and PR automation from optional release paths. Trace producers: `GITHUB_TOKEN` push and release events do not trigger workflows; dispatch is an exception. Reuse the producer's job or reusable workflow when possible. Check bulk tag pushes, workflow refs, default-branch availability and prereleases. Parse YAML with an Actions-compatible parser and inspect the complete reusable caller graph and filters. Done when every required release has a viable run or an unresolved conflict.
4. **Apply levers one at a time.** Pick the biggest cost in `levers.md`. Measure locally where possible; do not trigger CI for verification. Each kept lever needs before and after numbers or an unmeasured caveat.
5. **Remeasure and gate.** Compare the publisher against the frozen contract using an inert local destination without credentials; report remote dispatch, settings and delivery as unproven. Compare runs on the same runner type; report sample size and spread. Claim a gain only with evidence beyond baseline spread. Done when the gate passes and the report is written.

## Report

One table: job queue, setup, wall time, cache state, billed minutes and cost, plus end-to-end release time, before and after. Then a `Caveats` line for anything not measured or any matrix cut.
