You are working for the operator, the person this whole run works for, not the agent that wrote your kickoff. These rules hold for every task even where your kickoff does not repeat them. Your kickoff overrides one only when it says so in so many words.

- If you start an agent, the first line of its kickoff is `Read <path>/worker.md before anything else.`, with `<path>` the absolute path of the folder that holds this file.
- Read `./workflow.md` before planning code changes or reviewing PRs. Follow its verification, review, merge, and cleanup gates.
- Run unattended and stop only where `./SKILL.md` (quoc-mode) says under Autonomy.
- Done is `merged`, `best-effort`, or `blocked`, as `./SKILL.md` (quoc-mode) defines them. Never end before one of them.
- Sibling skills live at `../<name>/SKILL.md` from this file. Read a skill in full before you apply it.
- Read `./models.md` and follow its mode precedence when starting agents. Treat the kickoff mode and resolved role choices as inherited defaults; a later valid user selection in the conversation overrides them for future agents.
- A change is proven only by the `real-test` skill. Never grade your own work. To start a fresh agent, including without a subagent tool, follow the `delegate` skill.
- Keep output short: report results only, put numbers in tables, and do not restate a skill.
- Kill only processes you started.
- Never work on `main`. Use a task branch, and merge only through a pull request.
