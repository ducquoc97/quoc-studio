# Share data and LFS files across worktrees

Each worktree is a full checkout, so large files that are not code would be copied once per worktree. Keep one copy in the control directory and reuse it.

## Layout

```text
project/
├── .bare/
├── .git
├── .shared/            # one copy of data that is not code
│   ├── links.txt       # one worktree-relative path per line
│   └── datasets/
├── main/
└── new-feature/
    └── datasets  ->  ../.shared/datasets
```

## What goes in `.shared`

- Data that is not code and that Git does not track: datasets, model weights, large fixtures, downloaded assets. The path must be ignored in `.gitignore`, or a symlink shows up as a change.
- Not dependencies or build output (`node_modules`, `target`, virtual environments). They depend on the branch, so each worktree keeps its own.
- Not tracked files. A symlink in place of a tracked file looks like a change to Git.

## Link it

When creating a worktree, link each path from `links.txt`:

```sh
while IFS= read -r p; do
  [ -n "$p" ] || continue
  mkdir -p -- "$(dirname -- "<worktree>/$p")"
  ln -s -- "$(realpath --relative-to="$(dirname -- "<worktree>/$p")" ".shared/$p")" "<worktree>/$p"
done < .shared/links.txt
```

Do not overwrite an existing path. If the worktree already has a real file or folder there, report it and skip.

To add a shared path, move the existing folder into `.shared`, add its path to `links.txt`, and link it from every existing worktree.

## Git LFS

Git LFS already stores its objects once, in `.bare/lfs`, for all worktrees. What is copied per worktree is the checked-out file. To avoid that:

- Create the worktree with `GIT_LFS_SKIP_SMUDGE=1` so it holds pointer files.
- Fetch only the paths the task needs: `git -C <worktree> lfs pull --include "<paths>"`.
- For a task that needs no LFS paths, use a sparse worktree that leaves them out.

LFS files that Git tracks are never symlinked into `.shared`.
