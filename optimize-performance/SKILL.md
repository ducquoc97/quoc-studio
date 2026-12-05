---
name: optimize-performance
description: Profile each step of a program, then speed up the slowest step as far as it pays off, without changing results. Use for any speed, latency, throughput, memory, or cost task, and when a review claims a performance gain.
---

# Optimize performance

Measure first, change one thing at a time, never trade correctness for speed without telling the user. Terms (correctness gate, step, spread, stop point), runtime check, and report format: `details.md`. Area targets and tools: find the area in `areas.md` and read only that row.

To check a claimed gain only, run steps 2 and 4.2 to 4.4, then write one line: claim, measured gain, gate result.

## Steps

1. **Pick dimensions**: time, memory, size, cost, result quality, scaling with input size. Select one primary dimension and guard the others against regression. Mark unaffected ones `n/a: <reason>`. Unknown hardware, workload, or budget: ask the user (escalate), never guess.
2. **Freeze the test**: workload, inputs, seeds, hardware, dimensions, correctness gate. Include setup, output, cold and warm runs, and p95 and p99 where they apply (else `n/a`). Measure the baseline. Then run the runtime check in `details.md` before profiling or tuning.
3. **Profile every step**: table of step, primary dimension, share of total.
4. **Loop on the slowest step** not at its stop point:
   1. One hypothesis, one change.
   2. Rebuild and confirm the changed code ran.
   3. Compare at least 5 interleaved runs each for baseline and candidate.
   4. Run the correctness gate. Keep only if it passes and the gain beats baseline spread without worse p95 or p99; mark inapplicable tails `n/a: <reason>`. Otherwise revert.
5. **Done rule**: after a function works, measure baseline versus changed for each applicable dimension. Stop when the user's target is met. Otherwise, after each step reaches its stop point (`details.md`), profile again and take the next slowest; finish when every step is at its stop point.
6. **Report**: end with `Caveats` for anything not measured or not optimized.
