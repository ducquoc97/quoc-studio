---
name: escalate
description: Get a read-only second opinion from the strongest model before a design move. Use before adding or removing any user-visible behavior the user did not ask for (popup, window, overlay, screen, button, automatic action), before adding new state, ids, handshakes, or lifecycles to fix one symptom, when your own review finds a second bug in code you added, and when one /goal item has gone two continuations without a PASS.
---

# Escalate

The pattern this prevents: the cause is found early, then each fix adds a mechanism, each review finds a race in that mechanism, and the next fix adds another. The real fix was smaller and was never proposed. A model at medium effort cannot see this from inside its own plan. Run these steps before writing the code.

## Triggers

Any one of these fires the skill:

- The plan touches behavior the user did not ask to change. That includes a new or removed window, popup, overlay, screen, or button, or a changed automatic action.
- The plan adds state, ids, tokens, handshakes, timeouts, or a lifecycle to fix one symptom.
- A review or test found a bug in code you wrote this session, and this is the second such finding.
- One /goal item has had two continuations without a `PASS`.

When a trigger fires, the advisor call is your next action, before more code or more diagnosis. An unknown cause is a reason to ask, not a reason to wait.

## Steps

1. **Pin the ask.** Quote the user's words for the item you are on. List the behaviors they asked to change. Every other user-visible behavior is **frozen**: existing windows, popups, buttons, flows, defaults, and timing stay as they are.
2. **State the cause.** Write one sentence naming the first place the system goes wrong, plus the evidence (log, trace, timing, screenshot). If it is unknown, write `unknown` and list the evidence you have.
3. **Name the smallest fix.** Describe the change that removes or reorders the cause. Prefer delete, reorder, hide until ready, or reuse existing state over new mechanism. Estimate files and lines.
4. **Ask the advisor now.** Write a brief with the goal, the quoted ask, the frozen list, the cause or `unknown` with evidence, everything you added for this item so far, your next planned step, the smallest fix, and file pointers. Ask three questions. Is there a smaller fix that removes the cause? Does the plan change any frozen behavior? What would you delete? Run it as described in **Advisor**, then wait for its reply in the same turn. Done when its verdict line is in your notes.
5. **Act on the verdict.** Take the smaller fix and delete the mechanism it replaces. To keep your plan, write one sentence with evidence for why the smaller fix fails. A change to frozen behavior ships only after the user approves it. Until then, list it under **Proposed** in your report and keep building the rest.

In /goal runs, reread the full item list at every continuation and work the oldest unfinished item. After an item reaches `PASS` or escalation, move to the next item, so every item gets its share of the run.

## Advisor

The advisor reads only. It gets file pointers instead of pasted code, and it does not edit. Use the newest model in the strongest family at `xhigh` effort.

- **Codex**: call `spawn_agent` with `model` set to the newest `gpt-*-sol` slug in `~/.codex/models_cache.json` and `reasoning_effort: "xhigh"`.
- **Claude Code**: use `Agent` with `model: "opus"`, which is the newest Opus, and `effort: "xhigh"`.
- **Copilot CLI**: use `task` with the newest `claude-opus-*` or `gpt-*-sol` model in its model list.
- **Anywhere else, or when the tool rejects the model**: run `scripts/advise.sh <brief.md>` from this folder. Add `--vendor anthropic` for Opus. It prints the advisor's answer.

If the advisor and your plan still disagree after one round, ask a second advisor from the other vendor. Follow the two advisors if they agree.
