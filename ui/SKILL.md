---
name: ui
description: Design, change, review, and test user interfaces so they are consistent, calm, and free of flicker. Use for any plan, change, or review of something a user sees, in a desktop app, web, mobile, or TUI.
---

# UI

The user is detail-sensitive. A 2px misalignment, two buttons of different widths, or a one-frame flash reads as a bug. Aim for the UI with the fewest decisions, eye movements, and surprises.

## Self-improvement scope

On every screen you touch, fix each **Rules** violation without asking, even when the request did not mention it. Polish covers spacing, alignment, sizes, typography, contrast, labels, focus, states, transitions, the order of existing elements, and opening or collapsing an existing section. Adding a new screen, window, popup, control, step, or automatic action, or removing a feature, is frozen behavior. For those, use the `escalate` skill if installed, otherwise ask the user, and list the change under **Proposed**.

## Steps

1. **Map the UI.** Find the project's UI inventory: every screen, and for each screen every state. States include default, loading, empty, each error, success, disabled, long text, small and large window, and each theme. If no inventory exists, write it as a test script beside the project's tests and commit it. Done when every screen reachable from the app's entry points is listed.
2. **Plan the frame.** Before writing code, write down each touched view's width, minimum and maximum height, scroll region, and position, plus the slot each state fills. Every state renders inside the same frame, so a state change never moves the frame or its neighbors.
3. **Review against the rules.** Read every touched screen against each rule in **Rules** and the laws in `laws-of-ux.md`. List each violation. Done when every rule has been checked against every touched screen.
4. **Build** the change and fix every violation from step 3.
5. **Measure.** On every state of every touched screen, run the **Measure** check in `testing.md` over the whole screen and look at one screenshot. Fix each finding and measure again. Done when no finding remains without a written reason, and no screenshot shows anything you would still change.
6. **Test the whole UI.** Run the full inventory from step 1 against the real app and its real backend, as `testing.md` describes. Press Tab through each screen. Trigger every backend action, such as Save, and wait for its real result. Done when every `screen/state` line passes.
7. **Report.** End your reply with this block, every line filled from a command you ran. A line you cannot fill means its step is unfinished: go back and run it.

   ```
   Inventory: <path of the inventory test>, <N> screen/state lines
   screen/state: pass | fail: <reason>   (one line each)
   Keyboard: <screens tabbed through>, focus order ok | <problem>
   Backend: <each action triggered>: <real result seen>
   Measure: findings before <count by kind>, after <count by kind>
   Fixed: <each rule violation fixed>
   Proposed: <frozen changes for the user to decide> | none
   ```

## Rules

**Consistency**

- Use one spacing scale: the project's tokens, or multiples of 4px. The same relationship gets the same gap everywhere.
- Give each column one alignment edge. Labels, text, inputs, and buttons share left edges, and text in a row shares a baseline.
- Buttons in one group have equal height and equal width, and the group aligns to the content edge. Buttons with the same role have the same size on every screen.
- The same component keeps the same place and wording on every screen. The primary action sits in the same position everywhere.

**Layout**

- Content sits in a centered column with a readable maximum width and even whitespace around it. It never stretches edge to edge on a wide window.
- Spacing follows hierarchy: the gap between groups is larger than the gap between rows, which is larger than the gap inside a row.
- Related items share a card or section. In each row, the label (with an optional short muted hint) sits on one side and its control on the other, so labels form one edge and controls form another.
- Rows of one kind share one height and padding, and controls of one kind share one width.
- Surfaces are calm: neutral backgrounds, one accent color, secondary text smaller and muted, and one icon set at one size.
- Each pattern, such as a group, card, or row, is built once as a shared component and reused on every screen.

**Flow**

- Order elements in the order the user acts.
- Emphasis has levels. A page or dialog gets at most one strong highlight: the primary action, or one critical message when present. Each independent region (card, panel, widget) gets at most one light accent, such as bold text or a tinted color, never a solid primary button. A region never holds two highlights.
- Show short content directly. Collapse a section only when it is long (about 5 or more fields, or over half the view) and rarely needed. A 2 or 3 field password section stays open.
- Choose defaults that cover the common case, so the user reaches the result with the fewest clicks.
- Error messages say what happened in the user's terms and what to do next. Internal details go to the log.

**Accessibility** (WCAG 2.2 AA)

- Text contrast is at least 4.5:1. Large text (24px, or 18.5px bold), icons, and control borders are at least 3:1.
- Every action works by keyboard. Focus order follows visual order, and the focus ring is always visible.
- Every input has a visible label tied to it. Icon-only buttons have an accessible name.

**Platform**

- Follow the host platform's conventions: Fluent 2 on Windows, Apple HIG on macOS and iOS, Material on Android, GNOME HIG on Linux, and the project's design system on the web. This covers dialog button order (the primary button is leftmost on Windows and rightmost on macOS), system font, control sizes, title bar, and shortcuts.

**Stability**

- Reserve space for content that loads: a fixed frame, and placeholders at the final size.
- Show a window or view only after its first real frame is ready.
- A transition changes content inside a stable frame. Each frame the user sees is either the old state or the new one.
- Every action gives feedback within 400ms: a pressed state first, then progress.
