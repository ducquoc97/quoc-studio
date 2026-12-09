# Article

Ported from pstack writing-fragments, writing-shape, and writing-beats (now part of write-for-human). Use when the user wants to turn ideas or raw material into an article. Three stages run in order: fragments (explore), then shape or beats (exploit). Run `../unslop/SKILL.md` on the article text. If the user gave no path, ask once where to save, then remember it.

The user may start at any stage. Fragments are always optional if a pile of raw material already exists. After fragments, pick one of two ways to build: shape (block by block, a fixed structure) or beats (a journey the user steers option by option).

## Stage 1: Fragments

Pure explore. Widen what could be written, and do not commit to structure. Run a grilling session that interviews the user relentlessly about what they want to write, and collect fragments. Output: one markdown file of fragments. Done when the user says to stop, and every fragment from the session is in the file.

1. **Find the path.** If the user gave no path, ask once where to save, then remember it. Done when the path is known.
2. **Start the file.** On first write, put a single H1 with a working title and nothing else: no metadata, no table of contents, no date. Done when the file has the H1.
3. **Capture from the first message**, including the initial prompt. Fragments can come from either side of the conversation. Done when each one is appended.
4. **Append silently.** Do not ask permission for each fragment. Say "adding that" in passing. Before every write, re-read the file from disk, because the user may have edited it. Never overwrite. Done when no user edit was lost.
5. **Hunt for a leading word.** When the talk circles a recurring idea, push to coin a compact word for it. It shapes the structure and title later. Done when one is chosen or the user declines.
6. **Obey edits.** "Cut the last one", "rewrite that one sharper" and "merge those two" are first-class. Done when applied.

A fragment is any piece of text that might survive into the final article. The author must be able to tell what it means. It need not define its terms or be clear to a cold reader. The bar is good writing, not a self-contained argument. Think of a novelist's diary: unstructured noticings mined later. Fragments are mixed:

- A sharp sentence with no home yet.
- A claim with a one-line justification.
- A vignette: something that happened, a code snippet, a scenario, an analogy.
- A half-thought, such as "something about how X feels like Y, work this out later".
- A quote or an overheard line.
- A list of related observations.
- A complaint, a confession, a punchline.
- A **leading word**: a compact metaphor or coinage the whole piece hangs on, as _tracer bullets_ or _fog of war_ name a pattern. It is the most valuable fragment.

File format. Separate fragments with a horizontal rule. No headings in the body, no tags, no order beyond the order added.

```markdown
# Working title

A first fragment. It can be several paragraphs, and can include lists, code, or quotes.

---

A second fragment.

---

> A quoted line to keep.

A reaction to it.
```

## Grounding (used by shape and beats)

Every **concept** must be **grounded** before a block (or beat) can lean on it. The reader either walked in knowing it or met it in an earlier block. A block that reaches for an ungrounded concept loses the reader. The unit is the concept, not the word for it: a block can lean on an idea the reader lacks with no jargon in sight. Where a concept has a name (a **term**), grounding it means landing the idea and the term together.

A concept is grounded one of two ways:

- **Prerequisite**: the reader brings it. Fixed at the start.
- **Introduced**: a block establishes it, and it is grounded for every later block.

Each block therefore **requires** concepts that are already grounded and **grounds** new ones. Keep a running list of what is grounded and update it as each block lands. When the next move needs an ungrounded concept, ground it first, in this block or an earlier one.

The lever is what you make a prerequisite versus what you ground in the piece. Demand too much up front and readers are shut out. Ground too much inside and the opening drowns in definitions. Settle it with the user when you set prerequisites, and revisit it whenever a tempting block needs something nothing has grounded: add a grounding block before it, or promote the concept to a prerequisite.

## Stage 2: Shape

Exploit: the exploring is done and the pile is fixed. Commit to a structure and mine the pile to fill it. Output: a separate article file. The raw material file is read-only.

1. **Read the pile** end to end, in any format. Done when you can say what is in it.
2. **Set the prerequisites.** Settle with the user what the reader already knows. Everything else must be grounded by a block before a later block uses it. Done when the list is agreed.
3. **Draft 2 or 3 openings**, each implying a different thesis. Show all. The user picks or combines. The chosen opening defines what the article must do. Done when one is chosen.
4. **Grow block by block.** Ask "given this opening, what does the reader need to hear next?" and pull material from the pile. Each block may use only grounded concepts and grounds new ones. Argue the form of each block (prose, list, table, callout, quote, code) out loud with the user. Done when the block is agreed.
5. **Append as you go.** Write each agreed block at once, never batched. Re-read the file from disk before every write, and edit a rewritten paragraph in place. Done when the file shows every agreed block.
6. **Stop when the user says it is done.**

Treat the pile as a quarry, not a script: rework fragments so the article reads as one voice. Push back. Refuse weak transitions. Cut a paragraph that does not earn its place. Useful moves: "This sentence does two jobs, split it or pick one.", "The opening promised X. We drifted to Y. Re-thread it or change the opening.". Useful questions: "What does this paragraph do that the last one did not?", "If I cut this, what breaks?", "Why prose and not a list?". If the pile lacks something, name the gap: "We need an example here and the pile has none. Give me one or we cut this section."

Out of scope: new fragments outside the pile, editing the raw file, platform formatting, and frontmatter the user did not ask for.

Format arguments. Weigh these out loud with the user when choosing how to render a block.

- **Prose or list.** Prose carries argument. Lists carry parallel items. If items are not truly parallel, use prose.
- **Inline or callout.** Tips, warnings and asides go in callouts (`> [!TIP]`, `> [!NOTE]`) only if they would derail the main argument inline.
- **Table or repeated structure.** The same shape three or more times with the same fields is a table. Otherwise use prose with bold leads.
- **Quote or paraphrase.** Quote when the original wording is the point. Paraphrase when only the idea matters.
- **Code block or inline code.** Multi-line, runnable or illustrative code is a block. A single token or identifier is inline.

## Stage 3: Beats

Exploit, as in Shape, but commit to a path through the pile and mine it to fill each beat, choose-your-own-adventure style. Use it instead of Stage 2 when the user wants to steer. Output: an article file that grows one beat at a time.

A **beat** is one move: it sets a scene, lands a point, asks a question, drops an aside, or twists the angle, then stops where the next beat can pivot. It may be one sentence or several paragraphs. A beat needing five paragraphs and three subheadings is two beats, so split it.

1. **Set the prerequisites.** Settle with the user what the audience already knows. Everything else must be grounded by a beat before a later beat uses it. Done when the list is agreed.
2. **Offer 2 or 3 starting beats** from the pile. Each is a different entry point, uses only grounded concepts, and notes what it grounds. Show them before writing. Preview what the user's pick unlocks. Done when the user picks one.
3. **Write only that beat** to the article file, then stop. Done when it is in the file.
4. **Re-read the file from disk.** Offer 2 or 3 next beats, each reachable from the current grounded set, each noting what it grounds. Done when the user picks.
5. **Loop steps 3 and 4** until the journey reaches a natural end. The article ends when the journey is complete, not when the pile is empty. Leftover fragments are fine.

Rules:

- Pull from the pile freely: paraphrase, split, recombine or quote.
- Append one beat at a time and never write ahead.
- Preserve user edits absolutely. If the user substantially edits an earlier beat, let it change what comes next.
- On "rewrite that beat" or "try a different beat 3", edit in place and leave the rest alone.
- If a tempting beat needs an ungrounded concept, add a grounding beat first or promote the concept to a prerequisite.
