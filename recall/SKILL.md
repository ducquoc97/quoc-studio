---
name: recall
description: Use when the user says "recall my work on X", "catch me up", "what have I been working on", or "where did I leave off", and before starting or resuming work that earlier chats touched.
---

Ported from pstack.

# Recall

Before you start or resume work, rebuild the user's recent working context. Fixes already recorded as known are in `../session-retro/SKILL.md`; look them up there. Output: a brief with a capsule, thread status, problems and the next move. Done when it follows the contract below and every claim cites a chat or a source.

Keep it tight: read only what the in-scope threads need, then stop. Context lives in two records. Your chat history holds what you did and decided. The shared record holds what happened around the same code under other names: user reports, fixes that shipped and were reverted, errors still firing. It lives in source control, the issue tracker, chat and issue channels, docs, and error tracking.

1. **Route.** One specific chat to resume is a pickup, not this. If the user already gave a full state capsule (paths, branch, the change), use it and skip the mining. Done when this skill is the right one.
2. **Lock the scope.** Pin the window ("recent" defaults to the last 7 days), the topic if named, and the workspace (default the active one). Never read another project's transcripts unasked. State the scope back. Never turn "all" into "recent N". Done when the scope is stated.
3. **Fan out over chat history.** Start parallel subagents on a fast, cheap model (`../quoc-studio/models.md`, `../delegate/SKILL.md`), each taking a slice. Tell each to order by real modification time (`ls -t`), never by UUID name, grep the topic first, read only matching chats and relevant regions, and skip the current chat and noise (subagent, eval, test chats). Each returns one block per chat: topic, goal, decisions, open threads, struggles and corrections, artifacts (PRs, tickets, branches), citing the chat id. For one or two chats, search directly. Done when the main thread holds only findings.
4. **Sweep the shared record** whenever the topic names a feature, file, subsystem or bug. Start one investigator per source, in parallel with step 3, in agent mode because read-only strips MCP access. Ask each: what is the current state, what was tried and did not hold, what are users still reporting. A null result is a finding. Skip an unavailable source and say so. "My work on X" does not exempt it. Skip this step only for pure activity recall with no named target. Done when each source answered or was marked unavailable.
5. **Verify against live state.** Check each PR, branch and ticket found with `git` and `gh`. When the answer hinges on what an agent did, read the full transcript. Done when each artifact's status is current.
6. **Write the brief** to the contract, grouped by thread.

## Output contract

Capsule first, then threads, problems, next move. Detail goes below or is cut.

- **Capsule.** At most 5 bullets: what the work is and where it stands.
- **Threads.** One line each, with exactly one tag (a thread with no tag is not done, so tag it): `[merged #N]`, `[open PR #N]`, `[in flight <branch>]`, `[verified, uncommitted]`, `[reverted #N]`, or `[planned, not started]`.
- **Problems.** At most 5 recurring ones, including symptoms users keep reporting and any fix shipped then reverted.
- **Next move.** The single most useful concrete action.

If the brief outgrows a screen, cut detail before threads. Run `../unslop/SKILL.md` on it, cite chat findings by id and shared-record findings by source (PR number, ticket id, permalink), and strip private context before any public output.

Read `transcripts.md` for where each harness keeps its chat history.
