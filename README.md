# quoc-studio

![quoc-studio in 3 steps](docs/quoc-studio-flow.png)

quoc-studio is a set of agent skills that take a code change from idea to merged pull request without babysitting.
It plans with production gap discovery and a look at how other projects solve the same problem.
It hands work to fresh agents with a fixed brief and a model chosen per role (work, review, grade).
It proves each change with a real test run by a fresh tester and graded by a separate grader.
It gates every merge on an independent review posted to the PR.
It caps fix rounds and escalates to a read-only advisor instead of piling on fixes.
It records hard-won fixes so the next session starts with them.
It works with any harness that loads `SKILL.md` folders, such as Claude Code, Codex, or OpenCode.
Start with `quoc-studio`; it routes to the other skills when they apply.
Set the model mode for a conversation with `setup-quoc-studio`, or turn on the prompt hook with `setup-quoc-studio hook`.

## Install

Clone this repo, then copy or symlink the folders you need into your harness's skills folder, for example `~/.claude/skills/<name>` or `~/.agents/skills/<name>`. Keep the folders side by side: skills link to each other as `../<name>/SKILL.md`.

Core set: `quoc-studio`, `quoc-skill-creator`, `setup-quoc-studio`, `delegate`, `escalate`, `real-test`, `session-retro`, `production-gaps`, `foresee`, `decision-gate`, `probe-issue`, `long-task`, `code-literature-review`, `implicit-state`, `security-check`, `flow-diagram`, `optimize-performance`, `unslop`.

Extras you can skip: `ui`, `bare-repo-worktree`, `build-speed`, `ci-release`, `harness-handoff`, `autoresearch-*`, `llamacpp-*`, `architect`, `tdd`, `typescript-best-practices`, `diagnosing-bugs`, `write-for-human`, `deep-question`, `quoc-self-improve`, `how`, `why`, `in-your-own-words`, `ketchup`, `recall`, `blast-radius`, `show-me-your-work`, `perfect-docs`. The core uses them only when installed.

Run `scripts/check.sh` after editing: it checks front matter and that every relative link resolves. `core.txt` lists the core set.

## Load it on every prompt (optional)

Off by default. The hook adds a short reminder to each prompt, so the agent loads `quoc-studio` first. It costs a few hundred tokens per prompt, including small questions.

```sh
hooks/install.sh          # Claude Code and Codex
hooks/install.sh claude   # one harness
hooks/install.sh --remove # undo
```

It adds one `UserPromptSubmit` entry and leaves your other hooks alone. The first backup is saved next to the file as `.quoc-bak` and kept. It refuses a symlinked file (for example one managed by home-manager): add the hook to the real file by hand, using the command that the script prints. `--dry-run` says what it would change without writing. Codex asks you to approve the new hook the first time it starts. The hook points at this checkout, so rerun the install if you move it.

You can also run `setup-quoc-studio hook` in your agent. That installs only the harness you run in.

Set `QUOC_STUDIO_DIR` if the skills are not in `~/.claude/skills` or `~/.agents/skills`. Set `QUOC_STUDIO_HOOK=off` to silence it for one session.

## Workflow

| Step | Skill |
|---|---|
| Find what the plan misses | `foresee`, `production-gaps`, `code-literature-review` |
| Decide big choices | `decision-gate` |
| Build through fresh agents | `delegate`, `long-task` |
| Check for risk | `probe-issue`, `implicit-state`, `security-check`, `optimize-performance` |
| Prove it works | `session-retro`, `real-test` |
| Review and merge | `quoc-studio` workflow, `flow-diagram`, `escalate` |
| Add or change a skill | `quoc-skill-creator` |

## Credits

- **pstack** by Lauren Tan (https://github.com/backnotprop/pstack): the style, the principles, the three playbooks (feature, refactoring, multi-phase plan), and the PR body format, and the skills `architect`, `blast-radius`, `how`, `in-your-own-words`, `ketchup`, `recall`, `show-me-your-work`, `tdd`, `typescript-best-practices`, `unslop`, and `why`.
- **mattpocock/skills** by Matt Pocock (https://github.com/mattpocock/skills): review-axes, design-vocab, domain-docs, merge-conflicts, the PR body visuals, writing-for-agents, and the skills `diagnosing-bugs`, `perfect-docs`, and `tdd`.
- **pi-autoresearch** by Tobi Lutke and David Cortes (https://github.com/davebcn87/pi-autoresearch): `autoresearch-create`, `autoresearch-finalize`, `autoresearch-hooks`, and the `.auto/log.jsonl` log format. It was itself inspired by karpathy/autoresearch (https://github.com/karpathy/autoresearch).
- **show-me** by Dex Horthy (https://github.com/humanlayer/skills): the PR summary visuals.

See `THIRD-PARTY-NOTICES.md` for their licenses. quoc-studio is under the MIT License in `LICENSE`.
