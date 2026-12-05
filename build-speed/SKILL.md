---
name: build-speed
description: Use when builds, installs, or cold starts are slow across git worktrees, or when adding a worktree and its first build or test run takes long.
---

# Build speed across worktrees

Find repeated work across fresh worktrees, share it safely, and prove the gain.

## Steps

1. **Baseline.** Record the slow operation and its correctness gate. Use the same operation for first and warm runs, parallel checks, and remeasurement. Time the first run in a new worktree with existing shared caches, then a second run without changes, using `/usr/bin/time -v` or the tool's timing. Follow `../optimize-performance/SKILL.md` for the baseline, comparison, and keep rule. Restore a consistent initial cache state for each trial without disrupting other users. Measure globally cold runs separately if needed. Done when the gate passes and a table shows first and warm seconds, local disk per worktree, and shared disk counted once.
2. **Find duplicates.** For one worktree, list sizes including hidden entries (`find . -mindepth 1 -maxdepth 1 -exec du -sh -- {} +`), then classify each large item as build output, dependency store, environment, or data. Done when each large item has a class and a size.
3. **Share per class.** Pick the row below. Prefer a cache keyed by content (safe to share) over a shared output directory (unsafe if two builds run at once). Done when each large item is shared, or has a stated reason it cannot be.
4. **Guard against corruption.** Never let two worktrees write the same mutable path at once. Share read-only or content-addressed stores; give each worktree its own output unless the tool locks. Use hardlinks or reflinks only on one filesystem, and never edit a linked file in place. Done when the operation and correctness gate pass in two worktrees in parallel.
5. **Remeasure.** Repeat step 1, restoring a consistent cache state for each trial. Populate new shared caches as before a typical new worktree, and report the before and after cache states. Compare equal numbers of worktrees, counting local and shared storage together when claiming total disk savings. Account for hardlinks and reflinks when measuring physical disk use. Done when the table shows before and after for first build, warm build, local disk, shared disk, and total disk, and the tests still pass.

## Toolchain rows

| Toolchain | Duplicate | Share with | Hazard |
|---|---|---|---|
| Rust | `target/` | `sccache` as `RUSTC_WRAPPER`; shared `CARGO_HOME` | One `CARGO_TARGET_DIR` for all worktrees makes builds block on its lock and rebuild on flag changes |
| C, C++ | object files | `ccache` (set `CCACHE_DIR`), `ccache -s` for hit rate | Prefer relative paths. `CCACHE_BASEDIR` rewrites paths and can break Make or Ninja dependency detection; check incremental rebuilds if used ([manual](https://ccache.dev/manual/latest.html#config_base_dir)) |
| Node | `node_modules` | pnpm content store (hardlinks), or yarn/npm global cache | Run the install inside each worktree; never symlink `node_modules` from another worktree (versions differ by branch) |
| Python | virtualenv, wheels | `uv` cache (reflink or hardlink), shared pip cache | Editable installs point at one worktree; install per worktree |
| Go | build and module cache | default `GOCACHE` and `GOMODCACHE` are already shared | Safe by design; check they are not set per worktree |
| Nix | `/nix/store` | already shared; use a binary cache | Per-worktree `result` links only |
| Data, models | large downloads | symlink to one read-only copy, or reflink copy | Writers must copy first; symlink only read-only data |
| Env files | `.env`, secrets | read-only shared inputs and generated local files or overrides | Never commit secrets; keep writable files and ports per worktree |

## Output

Report the operation and correctness gate, plus a table of first and warm times, local and shared disk, and total disk before and after. State the initial cache conditions, shared items, worktree count, and parallel check.
