# Model modes

Which model each started agent uses. When a kickoff already supplies a mode and resolved role choices, use them, including in unattended workers. Otherwise use the user's explicit choice if present. If none, ask once per task, only in an interactive session where they can reply now: "Mode: budget (default), heavy, or custom? For custom, specify model and effort for work, review, and grade." With no answer, or in an unattended run, use `budget`. If the user chooses `custom` without all choices, ask for the missing choices before starting affected agents. Put the chosen mode and its resolved model and effort for every role in each kickoff, so agents can start their own agents without asking again.

Three roles. **Work**: author, tester, research, and other work. **Review**: independent reviewers, including the merge-gate and security reviewers, and the `escalate` advisor. **Grade**: the grader of `real-test`, who checks a report against criteria.

| Mode | Role | Claude Code | Codex |
|---|---|---|---|
| budget | work | `sonnet`, medium | `terra`, medium |
| budget | review | `opus`, medium | `sol`, medium |
| heavy | work | `opus`, xhigh | `sol`, xhigh |
| heavy | review | `opus`, xhigh | `astra`, xhigh |
| budget, heavy | grade | `haiku`, high | `luna`, high |
| custom | each | the user names model and effort per role | same |

Other harness (Copilot, OpenCode): work and grade use the harness default model, review uses the heaviest model it offers. Add a column when the user names models for it.

For presets and custom family names, use the highest version available across launch methods that supports the selected effort, then select a method that supports it. Honor a full custom model ID, subject to the merge gate. Sol or Astra both satisfy the merge gate's "heaviest model". Verify the resolved model for Claude Code agents, since a same-family alias can inherit the parent's version; when needed use a full ID in subagent frontmatter or `claude -p --model <full-id> --effort <level>`. For Codex, inspect available models and efforts for the launch method; the cache can suggest candidates with `jq -r '.models[].slug' ~/.codex/models_cache.json | grep -E -- '-sol$' | sort -V | tail -1`, replacing `sol` with the family. If no launch method supports a custom choice, report the affected role blocked until the user changes it. For a preset, report the limitation. For work or review, use the harness default only if it supports the selected effort and satisfies the role bounds below; otherwise report the affected role blocked. For grade, keep the selected family and effort or report grading blocked. A fallback or custom review model must still satisfy the merge gate; otherwise do not merge.

Under `quoc-mode` these rows govern model and effort for all started agents, including verification and delegated skills, instead of their own model defaults. Set them on the agent: a fresh, non-fork Claude Code `Agent` takes an alias in `model` and an `effort`; when using a full ID in frontmatter, omit the per-call `model` so it does not override the ID. `CLAUDE_CODE_EFFORT_LEVEL` overrides the agent's effort: if it conflicts, use a separate CLI launch with that variable unset and the selected effort. Codex: `codex exec -m <model> -c model_reasoning_effort=<level>`, or `spawn_agent` with `fork_turns: "none"` and the `model` and effort fields when supported. Verify the effective model and effort for each agent. Never use a stronger model than the row names for work, and never a weaker one for review.
