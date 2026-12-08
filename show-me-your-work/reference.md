# Show me your work reference

## Example

```
ts	phase	decision	why	evidence	result
2026-05-24T09:02:00Z	frame	counted the work first, about 100 components and roughly 75 hours	wanted to know the size before starting a long run	commit 3a9f1c2	found 5 things to sort out before starting
2026-05-24T09:40:00Z	harness	took screenshots of the old version before changing anything	so we can compare old against new and catch any visual change	scripts/snapshot.sh, baseline/	saved 120 reference screenshots
2026-05-24T12:30:00Z	widget	threw out a helper's work because its screenshots were blank	checked the real files instead of trusting its summary	worktree reset	reverted, tightened the instructions for next time
```

## Several runs in one log

A run is one agent conversation, including its later turns and any summary of it. A pickup, a replacement agent or a new chat starts a new run. When a run adds to a log that already has rows, its first row has phase `start`. So does its first row after another run's `start` row. A run that comes back in a later turn first reads the log's last rows to see whether another run wrote since. A `start` row names the `ts` range of the earlier rows this run did not write, and its evidence names this run, such as its agent id. Use phase `start` for nothing else.

## Audit scope

Each stretch of this run's rows begins at one of its `start` rows, or the first row if it created the log, and ends at the next `start` row of another run. The audit does not check rows outside those stretches. If this run's work shows one of them is wrong, supersede it like any wrong call. The audit never edits or removes a row, even an invented one. When a row records neither a real decision nor a real action, or its claim or evidence is wrong, add a row that supersedes it with what happened and a pointer that resolves.

## Reading this run's transcript

Read only the active workspace's session directory, never a glob across projects, which would read unrelated private chats. Locations are in `../recall/transcripts.md`. In Cursor, use the `agent-transcripts/` directory the system prompt names.
