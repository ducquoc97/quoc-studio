---
name: decision-gate
description: Decide big choices without babysitting. Use when choosing a design, runtime, model, or library, or fixing a platform bug with several fixes. Skip for small changes.
---

# Decision gate

Default: the agent decides. Ask the user rarely and once.

## Steps

1. **Research.** Study how others solve it (`../code-literature-review/SKILL.md`). Try the top 2 or 3 options as spikes in a scratch worktree, never in the task branch. Done when each option has a spike result.
2. **Cheap fix first.** If a cheap, easy-to-undo workaround exists, apply it now. Consider the rewrite only if the workaround is not enough.
3. **Decide.** If one option is clearly better, choose it and report `Decision: <choice> because <evidence>`. Do not ask.
4. **Gate.** Stop and ask only when all three hold:
   - It is hard to reverse or costly if wrong (runtime, model, data format, architecture).
   - The options differ in outcome, not just as variants of one approach.
   - Research and spikes still leave the evidence insufficient to choose.

   Otherwise pick the best-supported option, log the `Decision:` line, and continue.
5. **Ask once.** At most 1 stop per task. Batch every open question into it, and keep doing independent work meanwhile. Give at most 3 options, each with its spike result, long-term cost, and risk, then a recommendation. Done when the question is posted and the independent work continues.

## Report

One `Decision:` line per choice, plus the asked question if the gate fired. A frozen-behavior change still follows `../escalate/SKILL.md`.
