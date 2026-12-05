---
name: build-speed
description: Use when builds, installs, or cold starts are slow across git worktrees, or when adding a worktree and its first build or test run takes long.
---

# Build speed across worktrees

Each worktree is a fresh checkout, so it repeats work that one shared copy could do. Find the repeats, share them safely, and prove the gain.

## Steps

1. **Baseline.** Time a cold build (empty caches, new worktree) and a warm build (second run, no change) with `/usr/bin/time -v` or the tool's own timing. Run each 3 times and keep the median. Use `../optimize-performance/SKILL.md` for the method. Done when a table shows cold and warm seconds and disk used per worktree.
2. **Find duplicates.** For one worktree, list size by directory (`du -sh * .[!.]* | sort -h`), then classify each large item as build output, dependency store, environment, or data. Done when each large item has a class and a size.
3. **Share per class.** Pick the row below. Prefer a cache keyed by content (safe to share) over a shared output directory (unsafe if two builds run at once). Done when each large item is shared, or has a stated reason it cannot be.
4. **Guard against corruption.** Never let two worktrees write the same mutable path at once. Share read-only or content-addressed stores; give each worktree its own output unless the tool locks. Use hardlinks or reflinks only on one filesystem, and never edit a linked file in place. Done when two parallel builds in two worktrees both pass.
5. **Remeasure.** Repeat step 1 on a new worktree. Done when the table shows before and after for cold, warm, and disk, and the tests still pass.

## Toolchain rows

| Toolchain | Duplicate | Share with | Hazard |
|---|---|---|---|
| Rust | `target/` | `sccache` as `RUSTC_WRAPPER`; shared `CARGO_HOME` | One `CARGO_TARGET_DIR` for all worktrees makes builds block on its lock and rebuild on flag changes |
| C, C++ | object files | `ccache` (set `CCACHE_DIR`), `ccache -s` for hit rate | Absolute paths differ per worktree; set `CCACHE_BASEDIR` to the parent folder |
| Node | `node_modules` | pnpm content store (hardlinks), or yarn/npm global cache | Run the install inside each worktree; never symlink `node_modules` from another worktree (versions differ by branch) |
| Python | virtualenv, wheels | `uv` cache (reflink or hardlink), shared pip cache | Editable installs point at one worktree; install per worktree |
| Go | build and module cache | default `GOCACHE` and `GOMODCACHE` are already shared | Safe by design; check they are not set per worktree |
| Nix | `/nix/store` | already shared; use a binary cache | Per-worktree `result` links only |
| Data, models | large downloads | symlink to one read-only copy, or reflink copy | Writers must copy first; symlink only read-only data |
| Env files | `.env`, secrets | symlink to one file or generate per worktree | Never commit; keep ports unique per worktree |

## Output

Report a table of cold, warm, and disk before and after, the shared items, and the parallel-build check, in a few lines.
