---
name: probe-issue
description: Run the changed artifact for real, compare it with a baseline, and find anything abnormal in speed, memory, correctness, reliability, security, UI, cost, or compatibility. Use before merge for a change to something that runs, or when something "feels wrong".
---

# Probe issue

Passing tests do not rule out slow starts, leaks, broken old inputs, or a wrong look. Run it and look.

## Terms

- **Artifact**: the thing the user runs or reads, such as an app, service, CLI, model, library, or document.
- **Baseline**: the same artifact on the base branch, the last known good version, or the written spec.
- **Probe**: one controlled run that observes one property of the artifact.
- **Baseline for a new artifact**: the written spec or the user's limits. With neither, record absolute values as `n/a: no baseline`.
- **Anomaly**: a probe result outside the tolerance in the table, a new error or warning, or a visible difference from the baseline that the change did not intend.

## Steps

1. **Fix the artifact and the baseline.** Exercise both the way the user does (run, call, render, apply, or evaluate) with the same inputs and settings. Keep the host the same, except for the Compatibility area. A change that cannot affect anything the user runs or reads, such as a code comment, needs no probe; say why in one line. Done when both can be exercised.
2. **Pick probes.** From the table below, choose only the areas the change can affect, and list them before running. Do not list the others. Done when the list is written.
3. **Run each probe** on the baseline and on the changed artifact, once each, and 3 times only for a numeric property that matters to the change. Record both in a table. Done when every chosen probe has both results.
4. **Judge.** Mark an anomaly using the tolerance column. A user's own limit replaces it. Done when every probe has a verdict.
5. **Hand off each anomaly** to the skill in the last column. Probe again after the fix. Done when each anomaly is fixed and probes clean, or is reported. An anomaly the change intends, or that cannot be fixed, goes in the report and is never hidden.
6. **Report** with a table: probe, baseline, changed, verdict, and what was done.

## Probes

| Area | Probe | Tolerance | Hand off to |
|---|---|---|---|
| Speed | Start-up and idle time where they exist, and the latency or throughput of the main operation | Over 10% slower | **optimize-performance** |
| Build time | Cold and warm build time | Over 10% slower | **optimize-performance** |
| API slower than baseline | p50 and p95 of correct responses | Over 10% slower | **optimize-performance** |
| Memory and resources | Peak and steady memory, CPU, disk, and open files over repeated runs | Over 10% more, or any steady growth | **optimize-performance** |
| Correctness | Outputs on frozen inputs, edge inputs, empty and very large input | Any difference not intended | the `diagnosing-bugs` skill |
| Reliability | Restart, kill mid-run, repeat, run two at once, lose a dependency | Any crash, hang, or corrupt data | the `diagnosing-bugs` skill, plus **implicit-state** when the failure depends on order, timing, or environment |
| Cost | Calls, tokens, compute time, or storage per run | Over 10% more | **optimize-performance** |
| Security | Access, secrets in output or logs, untrusted input | Any new exposure | the `security-review` agent |
| UI | Every changed screen and state | Any item the `ui` skill lists | **ui** |
| Compatibility | Other OS, version, or configuration that is supported | Any new failure | the `diagnosing-bugs` skill, then **real-test** on the other target |

To add an area, add a row: probe, tolerance, fixing skill.
