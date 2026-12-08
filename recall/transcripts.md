# Where transcripts live

Each file is JSONL. Find the active workspace's directory for your harness. If you cannot tell which harness you are, check which of these exist for the workspace.

- **Cursor:** `~/.cursor/projects/<slug>/agent-transcripts/<uuid>/<uuid>.jsonl`. `<slug>` is the workspace path without the leading slash, each "/" turned into "-".
- **Claude Code:** `~/.claude/projects/<slug>/<session-id>.jsonl`. `<slug>` is the workspace path with every non-alphanumeric character turned into "-" (`/Users/you/proj` becomes `-Users-you-proj`).
- **Pi:** `~/.pi/agent/sessions/--<slug>--/<timestamp>_<id>.jsonl`. `<slug>` as for Cursor.
- **Codex:** `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl`, not grouped by workspace. Keep only files whose first line has `payload.cwd` equal to the workspace path.
- **OpenCode:** `~/.local/share/opencode/storage/`. Sessions are JSON files under `session/<project-id>/`, with messages under `message/` and `part/`.
