---
name: technical-writing
description: Technical-writing standard for docs, RFCs, readmes, PR descriptions, and commit messages. Use when writing or reviewing them.
---

# Technical writing

Write so a tired engineer understands on the first read. Run `../unslop/SKILL.md` on every text this skill touches. Done when the text has one mode, passes unslop, and no sentence has two readings.

- When a rule makes a sentence worse, fix it another way or leave it alone.
- Write the real symbol, file, flag, or command name, never a synonym.
- Use the words a developer says out loud. Explain a named pattern the first time.
- Mix sentence lengths. Have a view in explanation. Keep reference dry.

## Pick the mode first (Diátaxis)

One document, one mode. Split and link instead of mixing.

| Mode | Job | Rules |
|---|---|---|
| Tutorial | Learn by doing | Say what the learner builds. Each step shows a visible result and says what to expect. Link explanation. |
| How-to | Reach a goal | Assume competence. Action only, forks allowed. Name the guide by its task. |
| Reference | Look up facts | Describe only. Be dry and complete. Mirror the thing described. |
| Explanation | Understand why | One bounded topic. Give context, constraints, alternatives. Opinion is allowed only here. |

## Sentences to the reader (Google developer style)

- Say "you", in the present tense. Name who does what.
- Write instructions as commands. Put the condition first, then the common case.
- No "please". Never "simply", "easy", or "quickly" in a procedure.
- Don't pre-announce. Don't start consecutive sentences with the same phrase.
- Links say where they go. Headings carry the point. One h1, no skipped levels.
- Numbered lists for sequences, bullets otherwise. Introduce a list with a full sentence. Keep items parallel.
- Code in code font, UI elements in bold. Serial commas. No "etc.".

## One load per statement (STE)

- One instruction per sentence. One thought per sentence elsewhere.
- Split instructions over about 20 words and other sentences over about 25.
- Put the warning or condition before the step it guards.
- Keep "the" and "a". Give each word one meaning and each action one word.
- Avoid "-ing" words where you can.

## No sentence with two readings (Global English)

- Keep "only" and "not" next to the word they change.
- Break up long noun strings.
- Make every "it", "they", and "this" point at one thing, never at a whole clause.
- Keep "that" and the small words that show structure.
- Repeat the article in a series when it prevents a misread. Say which parts "and" or "or" joins.
- No slashes, no "(s)". Text in parentheses is a full grammatical unit.
- No idioms, colloquialisms, or Latin abbreviations.

## Repo specifics

- A PR body is a briefing a reviewer reads in under a minute. Link swarm logs, SHA lists, and metric tables.
- Product UI strings are not documentation. Use the product's copy guidelines.
- Indent code snippets with tabs. Write real paths. Make every count or tree claim true at the commit that lands it, and give the command that regenerates it.
