---
name: writing-shape
description: Use when the user has a markdown file of raw material, fragments, or a transcript and wants it shaped into an article, paragraph by paragraph.
---

Ported from pstack.

# Writing shape

Exploit: the exploring is done and the pile is fixed. Commit to a structure and mine the pile to fill it. Collecting fragments is `writing-fragments`. A journey chosen beat by beat is `writing-beats`. Output: a separate article file. The raw material file is read-only. If the user gave no article path, ask once and remember it.

1. **Read the pile** end to end, in any format. Done when you can say what is in it.
2. **Set the prerequisites.** Settle with the user what the reader already knows. Everything else must be grounded by a block before a later block uses it (`grounding.md`). Done when the list is agreed.
3. **Draft 2 or 3 openings**, each implying a different thesis. Show all. The user picks or combines. The chosen opening defines what the article must do. Done when one is chosen.
4. **Grow block by block.** Ask "given this opening, what does the reader need to hear next?" and pull material from the pile. Each block may use only grounded concepts and grounds new ones. Argue the form of each block (prose, list, table, callout, quote, code) out loud with the user. Done when the block is agreed.
5. **Append as you go.** Write each agreed block at once, never batched. Re-read the file from disk before every write, and edit a rewritten paragraph in place. Done when the file shows every agreed block.
6. **Stop when the user says it is done.**

Treat the pile as a quarry, not a script: rework fragments so the article reads as one voice. Push back. Refuse weak transitions. Cut a paragraph that does not earn its place. Useful moves: "This sentence does two jobs, split it or pick one.", "The opening promised X. We drifted to Y. Re-thread it or change the opening.". Useful questions: "What does this paragraph do that the last one did not?", "If I cut this, what breaks?", "Why prose and not a list?". If the pile lacks something, name the gap: "We need an example here and the pile has none. Give me one or we cut this section."

Out of scope: new fragments outside the pile, editing the raw file, platform formatting, and frontmatter the user did not ask for.

Read `grounding.md` for how concepts get grounded, and `formats.md` for the format tradeoffs.
