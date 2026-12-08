# Convert a normal clone to the hidden-bare layout

Use this when `.git` is a directory (an ordinary clone) and the user asked for worktrees or for this layout. If worktrees were only mentioned in passing, ask first. The conversion moves files, so check every precondition and stop on the first failure.

## Preconditions

```sh
root="$(git rev-parse --show-toplevel)"; cd "$root"
test -d .git                          # an ordinary clone, not a worktree
test ! -e .bare
branch="$(git branch --show-current)" # master, main, trunk, or any other name
test -n "$branch"                     # not detached
git diff --quiet && git diff --cached --quiet   # no tracked changes
test "$(git worktree list --porcelain | grep -c '^worktree ')" -eq 1
for f in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD rebase-merge rebase-apply; do test ! -e ".git/$f"; done
test -z "$(git ls-files -v | grep '^[Sh]')"   # no skip-worktree or assume-unchanged files
before="$(mktemp)"; git status --short --ignored > "$before"
```

`reset` drops skip-worktree bits, so stop if any file has one. Keep `$before`: Verify compares with it.

Untracked and ignored files are fine: they move with the checkout. The folder name is the current branch with `/` replaced by `-`.

## Submodules

A converted checkout cannot keep its submodule checkouts, because their `.git` files point at `../.git/modules/...`. If `.gitmodules` exists, run `git submodule status` first. Stop if any module shows `+`, has local or unpushed work, or has ignored files (`git -C <module> status --short --ignored` must print nothing), because `deinit` deletes the module's working folder. Otherwise run `git submodule deinit --all` before the move and `git submodule update --init` after it.

## Move

```sh
folder="$(printf '%s' "$branch" | tr / -)"
tmp="$(mktemp -d ./.move.XXXXXX)"
find . -mindepth 1 -maxdepth 1 -not -name .git -not -name "$(basename "$tmp")" -exec mv -- {} "$tmp/" \;
mv .git .bare
git --git-dir=.bare config core.bare true
printf 'gitdir: ./.bare\n' > .git
git worktree add --no-checkout "$folder" "$branch"
find "$tmp" -mindepth 1 -maxdepth 1 -exec mv -- {} "$folder/" \; && rmdir "$tmp"
git -C "$folder" reset -q
```

`git worktree add --no-checkout` registers the folder without touching files; `reset` rebuilds its index from `HEAD`, so tracked files stay unchanged. Finish with `git -C "$folder" submodule update --init` when the repo has submodules.

## Verify

- `git -C "$folder" status --short --ignored` prints the same lines as `$before` (the same untracked and ignored files, nothing else).
- `git worktree list` shows the bare control directory and `$folder` on `$branch`.
- `git -C "$folder" log --oneline -1` matches the commit from before.

If anything differs, stop. Nothing was deleted: the files are in `$folder` or still in `$tmp`, and `.bare` is the old `.git`.

Afterwards the control directory is not a checkout. Work in `$folder`, and use the other workflows in `SKILL.md` for new worktrees. Move large data that is not code into `.shared` as `shared-data.md` describes.
