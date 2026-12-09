---
name: write-for-human
description: Use when you write anything a person will read or copy, such as a report, status message, summary, explanation, or handoff. Not for UI strings, docs, or PR bodies.
---

# Write for human

A first draft serves the writer. Rewrite it for the reader before it ships. Output: the finished text, in the reader's language, paste-ready, after `../unslop/SKILL.md` has run on it. Done when step 5 passes.

Other skills own these parts.

| Part | Skill |
|---|---|
| AI tells, banned words, dashes | `../unslop/SKILL.md` |
| Docs, RFCs, readmes, PR bodies, commits | `../technical-writing/SKILL.md` |
| UI strings and word choice in Vietnamese or English | `../ui/copy.md` |
| Numbers in tables, report length | the "Markdown reports" rule in the global `AGENTS.md` |

## Steps

1. **Fix the reader.** Make a private note, never part of the reply: who reads it, what they do next (decide, act, forward, copy into a tool), where it lands, and the language. Chat replies use the user's language. Reports, markdown files, and other documents default to English unless the user asks for another language. For Vietnamese, follow `../ui/copy.md`. Done when the line exists and names an action.
2. **Lead with the point.** State what changed for the reader, or the answer, in the first one or two sentences. Done when someone who stops after those sentences knows the result and the next action.
3. **Cut to the size.** Pick the row below. Keep only what the reader needs to act. Leave method, evidence, and history out until asked. Done when the text fits its row and every sentence changes a decision or an action.
4. **Make it concrete.** Done when none of these remain:
   - a placeholder such as `XX%`, `TBD`, or `<value>` where a real value is known
   - a relative path or a bare filename for a file the reader must open (write the absolute path in one piece)
   - a command described in words instead of shown ready to paste
   - a term the reader never saw defined (one name per thing: unslop rule 11)
   - a number with no unit, scope, or date
5. **Cold read.** Start a fresh agent in `cheap` mode (`../quoc-studio/models.md`) with only the reader line and the text. It answers in at most 60 words: the point, the next action, and each line it reread or could not follow. Fix those lines and run again, at most twice. Start it as `../delegate/SKILL.md` says. Skip it for a chat answer or a message under 120 words, and reread against steps 2 to 4 yourself. Done when the restated point and action match yours.

## Size and format by kind

Each kind is one row. A new kind is a new row.

| Kind | Size | Format |
|---|---|---|
| Chat answer | The answer, then at most 3 supporting lines | Plain sentences |
| Message to paste into Slack, email, or a ticket | Under 120 words, one ask | Plain text, no markdown, no tables, no headers |
| Status or stakeholder update | Result, why it matters, next step, any ask | Short paragraphs or 3 to 5 bullets |
| Report | One page | Per the report rule above |
| Handoff | Goal, state, next step, what is blocked | Absolute paths and exact commands |
| File the user will open (PDF, doc) | As the report | Give the absolute path in the reply |

## When the user says it is too long or confusing

That is a failed step 3, not a style note. Cut at least a third, keep the point, and drop every sentence that explains how you got there. Do not add a summary on top of the old text.

## Report

Return the text. Add the absolute path of any file you wrote. 
