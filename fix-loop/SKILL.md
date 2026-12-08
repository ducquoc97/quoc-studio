---
name: fix-loop
description: Use at the start of a task that needs a real test, a push, or a hand test by the user, and when a PR reaches its second fix round.
---

# Fix loop

Cut the number of rounds. A gate round waits 10 to 30 minutes and model time is a small part of it, so each avoided round saves more than a faster model.

## Steps

1. **Contract check, before any code.** For each behavior the change adds (data read, data sent, when it acts), grep `docs/adr/` and `CONTEXT.md` and write each hit as "ADR n says X; the change does Y". A conflict goes to the user, or to a new ADR through `../decision-gate/SKILL.md`, before code. Done when every touched ADR is named, or the grep terms that found none are listed.
2. **Preflight, once.** Run each probe below. Done when no row is unknown, and each failure is fixed or already reported to the user with the work that continues without it.
3. **Reproduce it yourself.** Before asking the user to test, drive the real artifact (`../real-test/cross-os.md`) and reproduce each reported symptom, recording the result. Done when every symptom has a recorded reproduction, or a stated reason only a physical device or the user's own data can show it.
4. **Batch the fixes.** Open items are user reports, review blockers, nits, and flaky cases. Before the real test, check the blockers that recur: docs match the code, no source file over 800 lines, no ADR conflict. Fix every item, then run local checks, one real test, and one review. Done when the open list is empty or each leftover has a reason.
5. **Label each later commit** in the `workflow.md` rounds table as `docs`, `move`, or `behavior`. Only `behavior` reruns the real test (`../real-test/SKILL.md` step 6). For `move`, run the tests of the moved code and say so in the PR. Done when no later commit is unlabeled.
6. **One hand test per batch.** Send the user one message: the build or process id, numbered actions with the expected result of each, and a request for all results at once. Done when each case has its pass condition.
7. **Close out.** Open the PR as soon as a `PASS` covers the head, without waiting to be asked. End every turn with the PR state (none, open, merged) and the next gate. Done when the last line names both.

## Preflight probes

| Area | Read-only probe | On failure |
|---|---|---|
| Push | `gh auth status`; scopes include `workflow` when the diff touches `.github/workflows` | Tell the user now; keep working locally |
| New worktree | Time the first install and build; follow `../build-speed/SKILL.md` | Share caches before the first gate |
| Test machine | Run a harmless command on the real-test host (for Windows, PowerShell from WSL) | Fix the path before any test is written |
| Long session | After each gate, write the head SHA, open items, and decisions to a note file | Re-read the note after each compaction |

## Output

Report the round count, the rounds avoided by steps 3 to 5, and the PR state, in a few lines.
