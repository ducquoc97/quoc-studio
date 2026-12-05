---
name: optimize-performance
description: Profile each step of a program, then speed up the slowest step as far as it pays off, without changing results. Use for any speed, latency, throughput, memory, or cost task, and when a review claims a performance gain.
---

# Optimize performance

Measure first, change one thing at a time, never trade correctness for speed without telling the user. Terms (correctness gate, step, spread, stop point), runtime check, and report format: `details.md`. Area targets and tools: grep the heading in `areas.md` and read only that row.

To check a claimed gain only, run steps 2 and 4.2 to 4.4, then write one line: claim, measured gain, gate result.

## Steps

1. **Pick dimensions**: time, memory, size, cost, result quality, scaling with input size. Mark unaffected ones `n/a: <reason>`. Unknown hardware, workload, or budget: ask the user (escalate), never guess.
2. **Freeze the test**: workload, inputs, seeds, hardware, correctness gate. Include setup, output, cold and warm runs, and p95 and p99 where they apply (else `n/a`). Measure the baseline.
3. **Profile every step**: table of step, time, share of total.
4. **Loop on the slowest step** not at its stop point:
   1. One hypothesis, one change.
   2. Rebuild and confirm the changed code ran.
   3. Compare at least 5 interleaved baseline and candidate runs.
   4. Run the correctness gate. Keep only if it passes and the gain beats baseline spread without worse p95 or p99. Otherwise revert.
5. **Done rule**: after a function works, measure baseline versus changed for each applicable dimension. Loop until the stop point (`details.md`): no untried idea remains or 3 changes in a row gain nothing. Then profile again; take the next slowest step.
6. **Report**: end with `Caveats` for anything not measured or not optimized.
