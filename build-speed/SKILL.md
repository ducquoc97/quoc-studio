---
name: build-speed
description: Use when builds, installs, or cold starts are slow across git worktrees, or when adding a worktree and its first build or test run takes long.
---

# Build speed across worktrees

Find repeated work across fresh worktrees, share it safely, and prove the gain.

## Steps

1. **Baseline.** Record the slow operation and correctness gate. Use the same operation for first and warm runs, parallel checks, and remeasurement. Time a new worktree with existing shared caches, then repeat without changes. Follow `../optimize-performance/SKILL.md` for timing, comparison, and the keep rule. Restore consistent cache states for trials without disrupting others. Measure globally cold runs separately if needed. Done when the gate passes and a table shows first and warm seconds, local disk per worktree, and shared disk counted once.
2. **Find duplicates.** List checkout sizes including hidden entries (`find . -mindepth 1 -maxdepth 1 -exec du -sh -- {} +`). Include outputs and stores outside the checkout. Classify each large item as build output, dependency store, environment, or data, and per-worktree or shared. Record class, scope, and size.
3. **Share per class.** Pick the row below. Prefer content-keyed caches over shared outputs. Done when each item is shared or has a reason it cannot be.
4. **Guard against corruption.** Never let two worktrees write the same mutable path at once. Share read-only or content-addressed stores; give each worktree its own output unless the tool locks. Use hardlinks or reflinks on one filesystem; never edit linked files in place. Run the operation and correctness gate in two worktrees in parallel, comparing each worktree's output with its own expected output. If the candidate writes a shared cache, also run both against the same initially empty, isolated cache. Done when required checks pass.
5. **Remeasure.** Repeat step 1. Populate new shared caches as before a typical new worktree, and report before and after cache states. Compare equal worktree counts, counting local and shared storage for total savings. Account for hardlinks and reflinks in physical disk use. Done when the table shows before and after for first run, warm run, local disk, shared disk, and total disk, and the gate passes.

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
