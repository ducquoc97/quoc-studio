# Model modes

Resolve mode in this order: the latest valid user selection visible in this conversation, the inherited mode in the kickoff, then `budget` when Quoc mode is active. A later user selection overrides the inherited mode. Do not ask when no mode is specified. Keep any inherited `custom` role choices; ask only for missing choices. Put the selected mode and resolved model and effort for every role in each kickoff, so agents can continue without history.

If the user changes mode during an active task, use the new mode for agents started after that request. Agents already running keep their assigned model. In Codex, this table configures child agents only; use `/model <model> --reasoning=<level>` to change the current chat model.

Three roles. **Work**: author, tester, research, and other work. **Review**: ordinary independent reviewers, security reviewers, and the `escalate` advisor. **Grade**: the grader of `real-test`, who checks a report against criteria.

| Mode | Role | Claude Code | Codex |
|---|---|---|---|
| budget | work | `sonnet`, medium | `terra`, medium |
| budget | review | `opus`, medium | `sol`, medium |
| cheap | work | `haiku`, xhigh | `luna`, xhigh |
| cheap | review | `opus`, medium | `sol`, medium |
| heavy | work | `opus`, medium | `sol`, medium |
| heavy | review | `fable`, xhigh | `astra`, xhigh |
| budget, heavy | grade | `haiku`, xhigh | `luna`, xhigh |
| cheap | grade | `sonnet`, xhigh | `sol`, medium |
| custom | each | the user names model and effort per role | same |

Delegate escalation uses the first model for up to three unsuccessful attempts, then resolves the listed escalation model using the preset routing below. Apply this chain to the same role and task. If a resolved escalation has the same model and effort as the failed stage, do not retry it; report escalation unavailable when no distinct eligible pair remains. In `custom`, follow the user's exact choices and do not invent an escalation model.

| Mode | Claude Code delegate | Codex delegate |
|---|---|---|
| budget | `opus`, medium, then `fable`, medium after 3 unsuccessful attempts | `sol`, medium, then `astra`, medium after 3 unsuccessful attempts |
| cheap | `opus`, medium, then `fable`, medium after 3 unsuccessful attempts | `sol`, medium, then `astra`, medium after 3 unsuccessful attempts |
| heavy | `fable`, xhigh, then `fable`, max after 3 unsuccessful attempts | `sol`, xhigh, then `astra`, max after 3 unsuccessful attempts |

Pstack role lookup uses the same mode and role rows. Map `feature, refactoring`, `bug-fix`, `perf-issue`, `hillclimb`, `judgment and prose`, `arena runners`, and `swarm workers` to **work**. Map `arena cross-judge pool` and `interrogate reviewers` to **review**. Map a real-test grader to **grade**. When Quoc mode is active, pass the resolved model and effort explicitly and let this mapping override both model and effort from the separate Pstack settings file. Preserve each panel's configured number of seats. Arena's cross-judge requires a verified parent vendor and a different, verified candidate vendor. If either vendor is unknown, including an unresolved Cursor Auto parent, or no eligible model is available in the selected review row, skip the judge and report why instead of falling back to a Pstack default. Outside Quoc mode, Pstack settings continue to apply.

For presets on harnesses other than Claude Code and Codex, resolve each role in this order: use the Claude Code choice when the harness exposes that model and effort; otherwise use the Codex choice when exposed; otherwise use the harness's native mode mapping. Apply this priority to each delegate escalation stage, and require the exact model and effort pair to be available. For Devin, use its mode-specific family and effort below; during heavy delegate escalation, require the same family at max. For other harnesses, if no native mapping is listed or its mapped pair is unavailable, use the harness's best model at the selected mode's level and requested effort; report the role blocked if none fit. Do not choose a globally strongest model from another level. This priority applies to Cursor, Copilot, OpenCode, and Devin. Cursor uses the Claude Code choice when exposed, including when the parent is Auto. For arena cross-judges, still require a verified parent vendor and a different verified candidate vendor.

For Devin, select the highest exposed revision in the named family that supports the listed effort. For cheap, use the role's requested effort when exposed; otherwise use Devin's documented default. Check model and effort availability in the active product and account using the [Devin model catalog](https://docs.devin.ai/desktop/models#swe-2-swe-grep-swe-check). If the required pair is unavailable, use Devin's best model at the selected mode's level and requested effort; report the role blocked if none fit.

| Mode | Devin model | Effort |
|---|---|---|
| cheap | `SWE-1` family | role's effort when exposed; otherwise Devin's documented default |
| budget | `SWE-2` family | medium |
| heavy | `SWE-2` family | xhigh |

The protected merge-gate reviewer follows the selected mode's review role and the routing in this document. In `custom`, use the user's exact review model and effort. If the resolved reviewer cannot launch, do not merge.

In `custom`, honor the user's exact model and effort for each role; report unavailable choices instead of applying preset priorities or silently substituting a model.

For presets and custom family names, use the highest version available across launch methods that supports the selected effort, then select a method that supports it. Honor a full custom model ID. Verify the resolved model for Claude Code agents, since a same-family alias can inherit the parent's version; when needed use a full ID in subagent frontmatter or `claude -p --model <full-id> --effort <level>`. For Codex, inspect available models and efforts for the launch method; the cache can suggest candidates with `jq -r '.models[].slug' ~/.codex/models_cache.json | grep -E -- '-sol$' | sort -V | tail -1`, replacing `sol` with the family. If no launch method supports a custom choice, report the affected role blocked until the user changes it. For presets, follow the harness priority and mode-specific mapping above. Grade follows the selected mode's grade row and the same preset routing; keep the resolved model and effort pair fixed, or report grading blocked if no eligible pair resolves.

Under `quoc-mode` these rows govern model and effort for all started agents, including verification and delegated skills, instead of their own model defaults. Set them on the agent: a fresh, non-fork Claude Code `Agent` takes an alias in `model` and an `effort`; when using a full ID in frontmatter, omit the per-call `model` so it does not override the ID. `CLAUDE_CODE_EFFORT_LEVEL` overrides the agent's effort: if it conflicts, use a separate CLI launch with that variable unset and the selected effort. Codex: `codex exec -m <model> -c model_reasoning_effort=<level>`, or `spawn_agent` with `fork_turns: "none"` and the `model` and effort fields when supported. Verify the effective model and effort for each agent. Never use a stronger model than the row names for work, and never a weaker one for review.
