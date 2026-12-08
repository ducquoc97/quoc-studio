---
name: show-me-your-work
description: Use for long-running, unattended, autonomous or multi-phase runs, and for work a human reviews after stepping away. Keeps a decision log, one row per decision with its reason and evidence.
---

Ported from pstack.

# Show me your work

Keep one canonical log. Output: a TSV file with one row per decision, and an "Attention" section in your final reply. Done when the log passes the audit below and a reviewer on another model has flagged what needs attention.

## The format

A single TSV file. Cells stay single-line. Evidence is a pointer, never a paragraph. Start from `references/decision-log-template.tsv`. Columns:

- **ts.** ISO8601 timestamp.
- **phase.** The phase or workstream.
- **decision.** What was chosen or done, one line.
- **why.** The reason in plain words.
- **evidence.** A path or link that proves it: commit SHA, PR number, `file:line`, or an artifact, trace or screenshot path.
- **result.** The outcome: `tests green`, `reverted`, `pixel-diff 0`, `INCONCLUSIVE`, `open`.

## Steps

1. **Log each decision** with `scripts/log.sh <logfile> <phase> <decision> <why> <evidence> <result>`. It stamps `ts`, writes the header, strips tabs and newlines, and quotes cells starting with `=`, `+`, `-` or `@`. Write each row as you would tell a teammate, in plain words, through `../unslop/SKILL.md`. Log forks, finished units with their verification result, pivots and reverts with their trigger, blockers, and fixed gates. In a loop, log one row per iteration. Skip the trivial. Done when each decision point has a row.
2. **Place it.** By default the log is a working file and is not committed. Keep it at `decisions.tsv` in the work directory, or `.audit/<task-slug>.tsv` when several efforts run at once. Commit it only when a reviewer needs the trail to trust the result. Done when it sits in one of those places.
3. **Keep it append-only.** A wrong call gets a new row that supersedes it. Never edit or delete history. Prefer evidence from committed scripts over one-offs (`../quoc-studio/principles.md`, Encode Lessons in Structure). Done when no earlier row changed.
4. **Audit against the transcript** at the end of the run. Walk this run's rows against what happened: each row maps to a real decision, its evidence resolves, and any unlogged fork or abandoned approach is added. Fix the log with superseding rows, never by editing. Done when every row is checked.
5. **Cross-model review.** Before handing back, start a reviewer on another vendor's model than the one that did the work (`../quoc-studio/models.md`, `../delegate/SKILL.md`). It reads the trail and transcript and flags weak or missing evidence, skipped or unproven verification, risky choices in hindsight, and gaps a skim would miss. It does not redo the work. Self-review is not a substitute. Done when it returned.
6. **Report.** Every reply for a run with a trail ends with an "Attention" section. First line `reviewed by <model>`, then each flag pointing to rows or moments. "No flags" is valid.

Recording a fix after repeated failures is `../session-retro/SKILL.md`, not this log. Other skills route their audit trail here and do not restate the columns. To review a log, read top to bottom, follow the evidence pointers and spot-check. `column -s$'\t' -t decisions.tsv` renders it in a terminal.

Read `reference.md` for an example log, the rules for several runs in one log, and the transcript locations.
