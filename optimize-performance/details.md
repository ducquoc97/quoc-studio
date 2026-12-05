# Optimize performance: terms and report

## Terms

- **Correctness gate**: the check that the results stay the same. It is exact equality, or a tolerance the user stated. Define it before the first change. With no tests, save the baseline outputs on the frozen inputs and diff against them. Normalize documented noise such as timestamps, or ask the user.
- **Step**: one stage of the end-to-end path, such as load, parse, compute, write, or one request type.
- **Spread**: the largest minus the smallest baseline run. With fewer than 20 runs, p95 and p99 mean the slowest run.
- **Dimension**: what you measure and optimize, such as time, memory, or cost.
- **Stop point** for a step: no untried idea remains, 3 changes in a row failed the keep rule or were reverted, or the next idea is both **complex** and **small**. Complex means a new dependency, an architecture change, unsafe code, or a clear loss of readability. Small means the next idea is expected to save less than 5% of the end-to-end metric. A user's own limits replace these defaults.

## Loop rules

Use the primary dimension to rank steps and judge gains. Set and check tolerances for each other applicable dimension so a gain does not hide a regression. Try cheap and simple ideas first. Compare on the same inputs, resource limits, and host. Keep a change only if the median gain beats the baseline spread. Record why each reverted change failed. Step 2 is done when the baseline repeats and the gate passes on it.

## Runtime check (after step 2, before step 3)

Compare candidate runtimes, engines, models, or settings on the frozen workload and pick the fastest that passes the correctness gate. Tuning a slow runtime gains little. Done when the choice and its numbers are recorded.

## Changes that would alter results

A change inside the correctness gate is allowed, including lower precision when the user's tolerance covers it. If a gain needs a result change outside the gate (lower precision beyond it, a dropped input, a looser check, a different output order), do not apply it. Report the gain, the exact difference in results, and how to apply it. Never hide a correctness cost in an aggregate number.

## Report

Use tables: per dimension and per step before and after, kept changes with their gain, rejected ideas with the reason, and any result-changing option. End with a `Caveats` line: what was not measured or not optimized, such as other hardware or workloads. Never claim a gain for all inputs from one run or from an average.
