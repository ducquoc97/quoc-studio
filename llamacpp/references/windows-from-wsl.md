# Run llama.cpp tests on Windows from WSL

Read when a real test needs a native Windows run. `../../real-test/cross-os.md` already says to call PowerShell by full path, build in a copy on the Windows disk and never from `\\wsl$`. This file adds only llama.cpp specifics. Labels and evidence ids are as in `build.md`. `W` is `H/real-test-envi-windows-report-v6.md`, `V8` is `H/real-test-envi-vulkan-report-v8.md`.

## How a real run goes

| Step | Fact | Label |
|---|---|---|
| Call Windows | `/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe` by full path. | read-in-code (`../../real-test/cross-os.md`) |
| Host tools | The Windows host has only Git. Build tools come from WSL. | user-stated |
| No node on Windows | Node tests ran on WSL node 24. | measured (W, section A) |
| Build | clang-cl, lld-link and the xwin SDK from WSL, from a `git archive` of the exact SHA. | measured (H `envi-vulkan-fix-round3-report.md`, `real-test-envi-vulkan-report-v8.md`) |
| Work copy | Run from the user Temp or `C:\dev\<name>`. Delete the copy afterward. | measured (V8 cleanup note) |
| Control | Each check needs a control that must fail, such as wrong expected text exiting 101. | measured (W "Controls", V8 section 2) |

## Disk rules

| Fact | Label | Evidence |
|---|---|---|
| A full D: drive shuts WSL down. Clean build targets as you go. Delete only what you created. | user-stated | H `overnight-plan-2026-12-07.md` |
| The WSL disk file on D: only grows. Deleting files inside WSL does not free D:. D: showed 16 GB free after a cleanup, C: 17 GB. Compaction needs `wsl --shutdown`. See pitfall 15 in `test-and-pitfalls.md`. | measured | V8 final note |
| The shared cargo target cache is about 30 GB. Do not delete it unless D: is under 15 GB free. | user-stated | H `overnight-plan-2026-12-07.md` |
| Free space seen across runs | measured | D: 31 GB, 27 GB, 26 GB, 19 GB, 16 GB in the reports |

## Host load and noise

| Fact | Label | Evidence |
|---|---|---|
| Host load was logged once before each v8 run. It ranged from 0 to 100 percent over 74 runs, and 62 of them started at 60 or above. The V8 intro says 60 to 100 percent in every run. The logs show a wider range, so cite the range per run. | measured | `real-test-logs-envi/v8-656/*.log`, `host_cpu_load_pct_before`; V8 intro |
| CPU Q3 was 11.8 tok/s in v6 and about 4.4 tok/s in v8 on the same machine. | measured | W "Metrics", V8 section 2 |
| Same model, same samples, 4 interleaved CPU and Vulkan pairs, Vulkan faster in each. | measured | V8 section 2 |

Rule. Log host load before each run. Compare CPU and GPU only inside interleaved runs. Treat a gap under about 30 percent between two non-interleaved runs as noise. This threshold is inferred from W, where one head varied from 10.4 to 13.9 tok/s.

## Build traps seen on Windows

| Trap | Evidence |
|---|---|
| Ignored files (the VC runtime DLLs under `src-tauri/resources/vc-runtime`) are missing in a fresh worktree and break the app build. Copy them in. | H `envi-cuda-rocm-report.md`, W section C |
| One cargo target dir shared by three branches reused the first branch's artifacts. There was no "Compiling" line for the next two. Touch sources first and check for a "Compiling" line in each log. | H `envi-cuda-rocm-report.md` |
| Windows-only tests do not compile on Linux. A failing Windows-only test was found only on the Windows run. | V8 check 1, H `envi-vulkan-fix-round4-report.md` |
| Cache root under `C:\dev` (broad ancestor permissions) left the Vulkan pipeline cache off. Use the user Temp. | H `real-test-vulkan-windows-report.v1.md` |
