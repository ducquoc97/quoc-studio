# Model modes

Exception, applied first: for a change under `home/.agents/skills`, the tester and grader always use `cheap`, whatever mode is set. Its reviewer uses `cheap` over a `budget` or `heavy` mode, unless the user names a mode for that skill task; `custom` review choices still apply. Otherwise resolve mode in this order: the latest valid user selection in this conversation, the inherited mode in the kickoff, then `budget` when Quoc studio is active. Do not ask when no mode is specified. Keep inherited `custom` role choices; ask only for missing ones, never for the tester and grader of a skill change. Put the mode and the resolved model and effort for every role in each kickoff, so agents continue without history.

A mode change mid-task applies to agents started afterward; running agents keep their model. In Codex this table configures child agents only; use `/model <model> --reasoning=<level>` to change the current chat.

Three roles. **Work**: author, tester, research, other work. **Review**: independent reviewers, security reviewers, and the `escalate` advisor. **Grade**: the grader of `real-test`, who checks a report against criteria.

| Mode | Role | Claude Code | Codex |
|---|---|---|---|
| budget | work | `sonnet`, medium | `terra`, medium |
| budget | review | `opus`, medium | `sol`, medium |
| cheap | work | `haiku`, xhigh | `luna`, xhigh |
| cheap | review | `opus`, medium | `sol`, medium |
| heavy | work | `opus`, medium | `sol`, medium |
| heavy | review | `fable`, xhigh | `astra`, xhigh |
| budget, heavy | grade | `sonnet`, high | `terra`, high |
| cheap | grade | `sonnet`, high | `sol`, high |
| custom | each | the user names model and effort per role | same |

Only Claude Code and Codex are routed. On another harness, use its best model in the same tier as the row. If no grade pair resolves, report grading blocked.

## Hard work

Judgment work runs on the **hard pair**, so the stronger model runs only where it pays. The parent marks a task `hard` at kickoff and puts the pair in it; a work agent never upgrades itself. Hard pair: `opus`, medium (Codex `sol`, medium) in `budget` and `cheap`; in `heavy` the work row already is that pair; in `custom`, the user's review pair, never invented.

| Hard work | Stays on the work row |
|---|---|
| A design, interface, or naming | Edits that follow an agreed design |
| A choice among options that `decision-gate` covers | Tests, builds, and fixes with a known cause |
| A `production-gaps` plan, when delegated | Research and file reads |
| A bug diagnosis after one failed fix (load `diagnosing-bugs` if installed) | |
| Re-checking a non-hard agent's proposal before you build on it | |

This is an exception to the never-stronger rule below, and applies in a skill change too. Grading keeps its own row. Only the design-or-naming trigger of `escalate` skips a hard agent; its other triggers still apply. Re-checking a non-hard proposal on the hard pair is that trigger's advisor call, not a second check.

## Escalation

Applies to **work** and **review** only; **grade** stays fixed. After 3 unsuccessful attempts at the same task, run the next attempt on the pair below, by resuming the agent on it when the harness allows and the `delegate` resume limit permits, otherwise a new agent with the original brief, a short summary, and log paths. This is the model-level step of the 3-attempt cap in `workflow.md`. If it fails too, or the pair equals the failed stage's model and effort, try the one different route in `workflow.md` and report escalation unavailable. The merge-gate reviewer never escalates; if its resolved pair cannot launch, the merge is blocked. In `custom`, never invent an escalation model.

| Mode | Claude Code | Codex |
|---|---|---|
| budget, cheap | `fable`, medium | `astra`, medium |
| heavy | `fable`, max | `astra`, max |

## Custom

Honor the user's exact model and effort per role, except the tester and grader of a skill change, which use `cheap`. Report unavailable choices instead of substituting. The merge-gate reviewer uses the user's exact review pair; if it cannot launch, do not merge. Honor a full custom model ID. If no launch method supports a custom choice, report that role blocked.

## Pstack and launching

Pstack roles: map `feature, refactoring`, `bug-fix`, `perf-issue`, `hillclimb`, `judgment and prose`, `arena runners`, `swarm workers` to **work**; `arena cross-judge pool` and `interrogate reviewers` to **review**; a real-test grader to **grade**. Under Quoc studio this mapping overrides the Pstack settings file; keep each panel's seat count. Arena's cross-judge needs a verified parent vendor and a different verified candidate vendor; otherwise skip it and say why.

Under Quoc studio these rows govern every started agent. A fresh Claude Code `Agent` takes `model` (alias) and `effort`; a same-family alias can inherit the parent's version, so verify the resolved model, or use a full ID via `claude -p --model <full-id> --effort <level>`. `CLAUDE_CODE_EFFORT_LEVEL` overrides effort; if it conflicts, launch a separate CLI with it unset. Codex: `codex exec -m <model> -c model_reasoning_effort=<level>`, or `spawn_agent` with `fork_turns: "none"`; list slugs with `jq -r '.models[].slug' ~/.codex/models_cache.json`. Never use a stronger model than the work row (except Hard work and the escalation step above), nor a weaker tier than the review row.
