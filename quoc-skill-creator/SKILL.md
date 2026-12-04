---
name: quoc-skill-creator
description: Use when adding, splitting, renaming, or editing a skill under home/.agents/skills in this dotfiles repo.
---

# Quoc skill creator

A skill is a general framework: steps that fit any area, with the area-specific parts kept in a table or in a domain skill.

## Steps

1. **Check overlap.** List `home/.agents/skills`. If a rule already lives in another skill, point to that skill and do not copy the rule. Done when no rule appears in two skills.
2. **Write the framework.** Give each step a done condition and name the output shape. Put area-specific parts in a table where each area is one row (probe, tolerance, hand-off skill), so a new area is a new row and not a rewrite. Keep domain details in the domain skill, such as `llamacpp-speed`. Create `home/.agents/skills/<name>/SKILL.md` with `name` and `description` frontmatter, standalone in its own folder. Done when every step has a done condition and the area-specific parts are rows.
3. **Link it.** Add a "situation → **name**" line to the router, `quoc-mode`. Point to sibling skills at `../<name>/SKILL.md`. A skill that starts agents ships a short `worker.md` with the rules every agent follows, and each brief opens with `Read <path>/worker.md before anything else.`. Done when the router line and every `../<name>/SKILL.md` link resolve.
4. **Register it.** Add the three links (`.agents`, `.claude`, `.hermes`) in `nix/home.nix` and the name in `tests/agent-local-skills.test.sh`. Done when that test prints `ok`.
5. **Optimize token cost.** Run it after step 4. Two costs: load (its words) and run (tokens spent solving a task with it).
   - **Load cost.** The description says when to use the skill and nothing else, in at most 40 words (`sed -n 's/^description: //p' SKILL.md | wc -w`). The body has at most 600 words and 80 lines (`awk '/^---$/{f++; next} f>=2' SKILL.md | wc -w`, and the same `awk` piped into `wc -l` for lines). Move rare detail to a side file. Cut duplicated rules and restating examples.
   - **Run cost.** The goal is a correct result in few tokens. Use the `optimize-performance` skill, with 5 interleaved runs each (its minimum) of the skill before and after a change. For a new skill, the first draft is the baseline. For an edit, split, or rename, the old version is the baseline. First pick a small task from the skill's purpose and write its acceptance checks, before measuring. The metric is the tokens one fresh agent spends (the usage total shown when the subagent returns; if cache reads dominate and totals vary, compare output tokens and fresh input tokens instead). The gate is that the acceptance checks still pass. To profile, run a separate agent that lists its tool calls with the size of each result, so listing does not inflate the measured tokens, and fix the biggest first. Levers: a cheaper route to the same evidence (targeted reads, `--quiet`, `--jq`, `head`), a stated output shape and word limit, a capped brief that lists paths and delegates bulk reading, notes reused across agents, and removing steps that never change the result.

   Done when both counts and the line count are within budget, the body names its output shape, and the tokens before and after are recorded.
6. **Ship it** under `quoc-mode`. Brief the reviewer to stay read-only and answer in at most 250 words. Write the description and body word counts and the step 5 tokens before and after in the PR. Done when the review and `real-test` pass and the PR shows them.

## Report

Report what changed, which skills point to it, both word counts, tokens before and after, and the review and test results, in a few lines.
