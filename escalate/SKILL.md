---
name: escalate
description: Keep fixes at the cause and get a read-only second opinion from a fresh subagent. Use for any /goal or multi-item task, before changing behavior the user did not ask to change, before a fix that compensates for a known cause instead of removing it, before adding new state or mechanism for one symptom, and after a second bug in code you added this session.
---

# Escalate

Long runs fail in one shape. The cause is found early. Each fix then adds **compensation**: code that covers, waits for, retries, or gates around the cause instead of removing it. Each review finds a race in that compensation, and the next fix compensates again. The smallest fix is never written down, and the other items in the task sit untouched. A model inside its own plan cannot see this. The steps below make it visible.

## Terms

- **Frozen**: every behavior the user did not ask to change. That includes what users see, flows, defaults, timing, APIs, data formats, and config. A change to frozen behavior needs user approval.
- **Compensation**: a change placed downstream of a known cause, such as a loading or placeholder state, an overlay, a retry, a timeout, a fallback, a flag, a readiness handshake, a cache, or a guard. Compensation is legitimate only when the cause is outside your control.
- **Mechanism**: new state, ids, tokens, handshakes, queues, timers, lifecycles, windows, processes, or layers.
- **Ledger**: the list of every item in the task with its status (`open`, `PASS`, `blocked`, `proposed`) and continuations spent.

## Triggers

Any one of these makes the advisor call your next action, before more code or more diagnosis:

- The plan changes frozen behavior.
- The cause is named and the plan is compensation.
- The plan adds a second mechanism for the same item.
- A review or test found a bug in code you wrote this session, and this is the second finding.
- One item has had two continuations without a `PASS`.

An unknown cause is a reason to ask the advisor, not a reason to skip it.

## Steps

1. **Write the ledger.** For a task with more than one item, write every item in the user's words with its status as a table in your notes or reply. Update it after each step. Done when the table exists.
2. **Pin the ask.** For the current item, quote the user's words and list the behaviors they asked to change. Everything else is frozen.
3. **State the cause.** Write one sentence naming the first place the system goes wrong, plus the evidence. If it is unknown, write `unknown` and list the evidence you have.
4. **List fix candidates.** Write at least two fixes that act at the cause, smallest first. Draw from this menu before you invent new mechanism:
   - Revert or delete the change that introduced the problem.
   - Reorder the steps so the bad state never happens.
   - Defer the visible or irreversible step until the work it depends on is ready.
   - Reuse a signal, state, or API that already exists.
   - Narrow the scope to the case the user reported.
   Estimate files and lines for each candidate. Pick the smallest one that removes the cause, or write one sentence of evidence for why it fails.
5. **Check the triggers.** If any fires, run step 6. Otherwise implement the chosen candidate and test it.
6. **Ask the advisor.** Write a brief with the goal, the ledger, the quoted ask, the frozen list, the cause or `unknown` with evidence, every mechanism already added for this item, your next planned step, the fix candidates, and file pointers. Ask three questions. Is there a smaller fix that removes the cause? Does the plan change frozen behavior or add compensation? What would you delete? Run it as described in **Advisor** in this turn, then wait for the reply. Done when the advisor's verdict line is in your notes. A stated plan to call the advisor is not a call.
7. **Act on the verdict.** Take the smaller fix and delete the mechanism and compensation it replaces. To keep your plan, write one sentence with evidence for why the smaller fix fails. List any change to frozen behavior under **Proposed** in your report until the user approves it.
8. **Rotate.** When the item reaches `PASS`, `blocked`, or `proposed`, or after two continuations without progress, update the ledger and move to the oldest `open` item. The task is done only when every ledger item has a final status.

## Advisor

The advisor is a fresh, read-only subagent spawned with the harness's own subagent tool, such as `spawn_agent` in Codex, `Agent` in Claude Code, or `task` in Copilot CLI. Start it without your conversation history (in Codex, `fork_turns: "none"`), so it judges the brief and not your reasoning. It gets file pointers instead of pasted code, and it does not edit. Under `quoc-mode`, use the review row of its `models.md`, including effort. Otherwise leave the model unset and pick effort by the item's difficulty:

| Item | Effort |
|---|---|
| UI, copy, config, or a small local fix | `medium` |
| Backend, data, concurrency, security, or math | `high` |
| Research, or a cause still `unknown` after two attempts | `xhigh` |

If the advisor and your plan still disagree after one round, ask a second advisor. Outside `quoc-mode`, raise effort one level. Follow the advisor when the two agree.
