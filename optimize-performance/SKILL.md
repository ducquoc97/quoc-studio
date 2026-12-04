---
name: optimize-performance
description: Profile each step of a program, then speed up the slowest step as far as it pays off, without changing results. Use for any speed, latency, throughput, memory, or cost task, and when a review claims a performance gain.
---

# Optimize performance

Measure first, change one thing at a time, and never trade correctness for speed without telling the user.

To check a claimed gain only, run steps 1 and 3.2 to 3.4 on the claim and skip the rest. Then write a one-line report: claim, measured gain, gate result.

## Terms

- **Correctness gate**: the check that the results stay the same. It is exact equality, or a tolerance the user stated. Define it before the first change. With no tests, save the baseline outputs on the frozen inputs and diff against them. Normalize documented noise such as timestamps, or ask the user.
- **Step**: one stage of the end-to-end path, such as load, parse, compute, write, or one request type.
- **Spread**: the largest minus the smallest baseline run. With fewer than 20 runs, p95 and p99 mean the slowest run.
- **Metric**: what you optimize, such as time, memory, or cost. "Time" below means the metric.
- **Stop point** for a step: no untried idea remains, 3 changes in a row failed the keep rule or were reverted, or the next idea is both **complex** and **small**. Complex means a new dependency, an architecture change, unsafe code, or a clear loss of readability. Small means the next idea is expected to save less than 5% of the end-to-end metric. A user's own limits replace these defaults.

## Steps

0. **Check the runtime.** Run this after step 1 has frozen the workload and the correctness gate, and before any tuning. Compare the candidate runtimes, engines, models, or settings on the frozen workload, and pick the fastest one that passes the correctness gate. Tuning a slow runtime gains little. Done when the choice and its numbers are recorded.
1. **Freeze the test.** Fix the workload, inputs, seeds, hardware, metric, and correctness gate. Include setup and output work. Where they apply, include cold and warm runs and the tail (p95, p99) as well as the average. Mark any that do not apply `n/a: <reason>`. Measure the baseline. Done when the baseline can be repeated and the gate passes on it.
2. **Profile every step.** Time each step with a profiler or timers. Write a table of step, time, and share of the total. Shares are of the measured end-to-end total. Done when the table is written.
3. **Take the slowest step** that has not reached its stop point, and loop:
   1. State one hypothesis and make one change.
   2. Rebuild, and confirm the changed code was the code that ran.
   3. Compare baseline and candidate in at least 5 interleaved runs each (alternate baseline, candidate, baseline, ...) on the same inputs, resource limits, and host.
   4. Run the correctness gate. Keep the change only if the gate passes, the median gain is larger than the run-to-run spread of the baseline, and p95 and p99 do not get worse. Otherwise revert it and record why.
   5. Try cheap and simple ideas first. Leave the step when its next idea is at the stop point.
4. **Profile again, then move to the next slowest step.** Done when every step is at its stop point or the user's target is met.
5. **Report.**

## Changes that would alter results

A change that stays inside the correctness gate is allowed, including lower precision when the user's stated tolerance covers it. If a gain needs a result change outside the gate, such as lower precision beyond it, a dropped input, a looser check, or a different order of output, do not apply it. Report it to the user with the gain, the exact difference in results, and how to apply it. Never hide a correctness cost in an aggregate number.

## Report

Use tables: per step before and after, kept changes with their gain, rejected ideas with the reason, and any result-changing option. Say what was not measured, such as other hardware or workloads. Never claim a gain for all inputs from one run or from an average.
