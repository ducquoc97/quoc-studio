# Ketchup reference

## Rules that keep the reply decidable

- The reply alone must be enough to decide. A link can add depth but never replaces an item.
- Never use a count in place of a list, and never shrink items to fit a word count.
- A step you would take first goes in your pick. So does anything that must happen first or cannot be undone.
- Each summary line stays true when read alone, and leaves out anything the action items already say.
- Name any bug found and fixed on the way.

## Shape of the action items

- A call about one item is one bullet: the call, your pick, what it changes for users, the evidence behind your pick, and its risk, with the item named once.
- When items share a call, write the call and your pick once. Then give each item its own bullet, riskiest first: link and name, what it changes for users, the evidence, and its risk. Name an item's pick only where it differs.
- A step the user did not ask for and the work does not need is not an action item, unless it is irreversible and waiting on the user. Give it one line and no visual.
- For a call between options, give every option the work weighed, each with what it gets the user and what it costs, and the current state. Those costs are the call's risk, so add no separate risk line. When screenshots show the options, write each option's gain and cost under its screenshot.
- Two items need well under 150 words in all, not counting pictures. Thirty need far more.

## Visuals

A visual is a screenshot, a video, a Mermaid diagram, a chart, or a generated image. A Markdown table is not a visual.

- Draw when a picture beats sentences: how a design works, a PR stack or dependency chain with each state, a before and after of a fix, or options side by side.
- Never draw a status list, a list of action items, or boxes with nothing connecting them. Never give a fact twice across text and visuals.
- Keep each visual readable at a glance: at most six boxes, at most eight words in each, labels in plain words.
- Embed screenshots and videos inline when the change is visible. If a visible change has none, mark its summary line "No screenshot yet" and say what changed on screen.
- Draw diagrams and charts only from facts you have. Never invent a number, and never draw or generate a screen you did not capture. Link only artifacts that exist.
