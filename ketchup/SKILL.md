---
name: ketchup
description: Use when the user asks to be caught up on what changed in this chat since their last message, or returns after a long run. Lists every call waiting on them with what they need to decide it.
---

Ported from pstack.

# Ketchup

Catch the user up on what changed since the last message they wrote before the catch-up request. Then lay out every call waiting on them so they can decide from your reply alone. Notifications and subagent results are not their messages. Assume they remember their last message and nothing after it. Output: one reply with a summary and the action items. Done when each item has what the user needs to decide it.

Voice: plain words, short sentences, no jargon, like one person catching up another (`../quoc-studio/style.md`). Say what changed for the user, not how you did it: "the tests pass", not "CI is green". Leave out hashes, file paths, commands, build numbers and test counts unless the user needs one to act. Name each PR, branch or agent as the user knows it. If a fact needs context, give it or drop the fact.

1. **Gather, read-only.** Do not change code, start an app or a job, or post anything. Collect your own work since that message, subagent reports, and messages from anyone else. Check the current state of each PR, CI run or agent the chat touched. Check each number you show against its source, and say when you correct one. Done when every fact is current.
2. **Find the action items.** An action item is a call or step only the user can take: a product choice, an approval, an irreversible action, or access you lack. Include any still waiting, even from before their last message. Work you can do yourself is not one. Never invent a call. For each, collect its link, what it changes for users, the evidence for your pick, its risk (write "unknown" if you do not know), and your pick. Done when each item has these.
3. **Write the reply.** Open with one short sentence naming what waits on the user, or saying nothing does. If nothing happened and nothing waits, say so and stop. Then, in this order:
   - What happened, in under 100 words, pictures first. Embed screenshots and videos the work produced, then a diagram if it explains a change.
   - One short bullet per thing the user asked for: what came of it and whether it is done, running, failed or not checked. Write each as you would say it aloud. Never mark done what still waits on the user.
   - At most three short lines that change what the user knows or must do, then one line on work you can still do yourself.
   - The action items, about 30 words each. Ask the call the user owns, give your pick, and name the PR, issue or agent number. Give each item's risk even when low. Say what waiting costs only if it is more than a delay.
4. **Size.** The reply grows with the item count. Never cut items to hit a word count, and never replace an item with a link. Done when no item is dropped.

Read `reference.md` for the rules that keep the reply decidable, how to shape calls with many items or options, and for visual rules.
