---
name: optimize-performance
description: Profile each step of a program, then speed up the slowest step as far as it pays off, without changing results. Use for any speed, latency, throughput, memory, or cost task, and when a review claims a performance gain.
---

# Optimize performance

Measure first, change one thing at a time, protect correctness. Rules and report: `details.md`. Area targets: `areas.md`.

Verifying an existing claim? Run steps 1 and 2 on its supplied setup and reference, then compare its candidate and reference as in `details.md`. Confirm each ran; report claim, gain, and gate without changing either.

## Steps

1. **Pick dimensions**: time, memory, size, cost, result quality, scaling. Pick the primary metric and direction; set guard limits for other applicable dimensions. Mark unaffected ones `n/a: <reason>`. Ask about unknown hardware, workload, or budget.
2. **Freeze the test**: workload, inputs, seeds, hardware, metrics, guard limits, correctness gate, setup and output work. Include cold and warm runs and latency p95 and p99 where applicable; otherwise mark `n/a: <reason>`. Confirm correctness before optimizing; measure a repeatable baseline that passes the gate.
3. **Profile and check runtime**: profile every original step, then run the runtime check (`details.md`). Reprofile after a runtime change. Rank by impact; show shares only for additive metrics.
4. **Loop on the highest-impact step** not at its stop point:
   1. One hypothesis, one change.
   2. Rebuild and confirm the changed code ran.
   3. Compare candidate and baseline as in `details.md`.
   4. Apply the acceptance rule; otherwise revert and record why.
5. **Done rule**: measure every applicable dimension before and after. Stop when the user's target is met or every step stops. After a step stops, reprofile and take the next step.
6. **Report**: end with `Caveats` for anything not measured or optimized.
