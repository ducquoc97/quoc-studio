Ported from mattpocock/skills pr and poteto-mode (pstack); reads as part of quoc-studio. The six headings and rules are poteto-mode's, Caveats is added by quoc-studio, and the visuals are from pr.

<!-- Summary visuals adapted from Dex Horthy's show-me skill: https://github.com/humanlayer/skills (plugins/show-me) -->

# PR body

Title: `type(scope): subject`. Open every PR ready for review, never as a draft. Write the body with real newlines, 40 lines at most, and use the terms in `CONTEXT.md`. Skip preambles. Put evidence logs, run histories, and long tables in a file or a PR comment and link to them. The grader's verdict and the `REVIEW <head SHA> <model>` line go in PR comments.

Use these `##` headings in this order and drop the empty ones:

```markdown
## Why
<the goal and what was wrong, in one or two sentences>

## What changed
<the smallest visual that makes the point>

## Scope
<what is in and what is out>

## Tradeoffs
<only the rejected alternatives a reviewer would otherwise ask about>

## Blast Radius
**Door:** <one-way or two-way>, <optional reason>
**Radius:** <one word>, <optional ramifications>

## Verification
- **Before:** <screenshot, output, or failing test>
  **After:** <screenshot, output, or passing test>

| PR | head | fix rounds | reviews | tests |
|---|---|---|---|---|

Retro: <the line `session-retro` gives>

## Caveats
- <each review nit, and anything not measured>
```

## What changed

Pick one visual, rarely two, and place it beside the sentence it supports. Keep only the calls, files, states, and boundaries the reader needs.

- Logic as pseudocode:

```text
on(save)
  if content is unchanged
    return cached result
  write new content
```

- Runtime control flow as a call tree; UI structure as a component tree in the same shape, with the owning file in parentheses:

```text
submitForm
  createSession
    persistPrompt
    launchAgent
```

- File roles or a broad refactor as a shallow file tree:

```text
src/
├── commands/   # parses user actions
└── sessions/   # owns session state
```

- What changes inside a shape that already exists, as a `diff` of any of the forms above:

```diff
 submitForm
   createSession
     persistPrompt
+    expandSkillMention
     launchAgent
```

- A flow change (actors, states, failure paths): the `flow-diagram` mermaid block and its legend.
- Mostly new code, or a copyable target shape: the whole block.

## Blast Radius

- **Door**: a two-way door is cheap to roll back. A one-way door destroys data or locks in a hard-to-reverse choice, such as a migration, a deletion, a release, or a public interface.
- **Radius**: who or what breaks if this is wrong, such as consumers, layout, mobile, installed config, or every agent run.

## Verification

Show before and after. For a visual change, `ui` screenshots linked from `pr-assets` come first. Otherwise show execution: the exact test that failed and now passes, or command output. For a skill change, add the description and body word counts. Keep the Rounds table current as `workflow.md` defines it.

## Caveats

Every review nit goes here, plus anything not measured or not optimized.
