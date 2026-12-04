---
name: quoc-skill-creator
description: Create or change a skill in this dotfiles repo so it is standalone, general, short, and cheap to run. Use when adding, splitting, renaming, or editing any skill under home/.agents/skills.
---

# Quoc skill creator

A skill is a general framework: steps that fit any area, with the area-specific parts kept in a table or in a domain skill. It must stay short, because every run pays for its words.

## Steps

1. **Check overlap.** List `home/.agents/skills`. If a rule already lives in another skill, point to that skill and do not copy the rule. Done when no rule appears in two skills.
2. **Write the framework.** Give each step a done condition. Put area-specific parts in a table where each area is one row (probe, tolerance, hand-off skill), so a new area is a new row and not a rewrite. Keep domain details in the domain skill, such as `llamacpp-speed`. Examples: `probe-issue` and `optimize-performance`. Create `home/.agents/skills/<name>/SKILL.md` with `name` and `description` frontmatter, standalone in its own folder. Done when every step has a done condition and the area-specific parts are rows.
3. **Keep it cheap.**
   - The description says when to use the skill and nothing else.
   - The body stays under 80 lines. Move rarely needed detail to a file in the same folder that is read only when needed.
   - The skill says what it returns: a table for numbers, a word limit, and results only, never a restatement of the skill.
   - A brief that starts an agent names the output shape and its length limit, and lists the paths to read instead of pasting content.

   Done when the body is under 80 lines and names its output shape.
4. **Link it.** Add a "situation → **name**" line to the router, `quoc-mode`. Point to sibling skills at `../<name>/SKILL.md`. A skill that starts agents ships a short `worker.md` with the rules every agent follows, and each brief opens with `Read <path>/worker.md before anything else.`. Done when the router line and every `../<name>/SKILL.md` link resolve.
5. **Register it.** Add the three links (`.agents`, `.claude`, `.hermes`) in `nix/home.nix` and the name in `tests/agent-local-skills.test.sh`. Done when that test prints `ok`.
6. **Ship it** under `quoc-mode`. Brief the reviewer to stay read-only and answer in at most 250 words. Done when the review and `real-test` pass.

## Report

Say what was added or changed, which skills now point to it, and the review and test results, in a few lines.
