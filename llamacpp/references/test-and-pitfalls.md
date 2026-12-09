# Test metrics and known pitfalls

Read before you write a model test brief or report a llama.cpp result. Labels and evidence ids are as in `build.md`. Rows tagged `envi` hold only for the envi and envi-models repos. `V8` is `H/real-test-envi-vulkan-report-v8.md` and `W` is `H/real-test-envi-windows-report-v6.md`. The general test method is `../../real-test/SKILL.md`. Speed method is `../../llamacpp-speed/SKILL.md`.

## What every model test logs (user rule)

Source: M `real-test-log-model-metrics.md`, set by the user on 2026-12-07.

| Metric | Applies to | Rule |
|---|---|---|
| Speed | all models | tok/s for token workloads, latency for translation, per sample |
| Load time | all models | cold and warm, as two numbers |
| Peak RAM | all models | worker working set, sampled about every 100 ms |
| Peak VRAM | GPU runs | on Intel use shared GPU memory counters, say so |
| RTF | ASR and TTS | processing time divided by audio time, below 1 is faster than real time |
| Quality | all models | accepted fixtures, output against expected text, WER where a reference exists |
| CPU against GPU | GPU runs | same samples, same host, interleaved |
| Anything else | all | write "not measured". Never estimate. |

The report names the sample set and the hardware. The grader checks that numbers exist and are plausible. Keep raw numbers in the logs.

## Known pitfalls

| # | Pitfall | Label | Evidence |
|---|---|---|---|
| 1 | Host load changes CPU speed by 2 to 3 times. Compare only interleaved runs. In the v8 logs host load before each run ranged from 0 to 100 percent (74 runs, 62 at or above 60, 31 at 100). | measured | V8 intro; W "Metrics"; `real-test-logs-envi/v8-656/*.log`, `host_cpu_load_pct_before` |
| 2 | A shorter or incomplete output can look faster. Check raw output and termination limits. | inferred | `../../llamacpp-speed/SKILL.md` |
| 3 | A single Qwen3-ASR request of 61 s fails with exit 101. The engine caps one request at 240,000 samples (15 s, `MAX_SAMPLES`). Product code splits audio into 15 s windows. (envi) | measured (exit 101), read-in-code (cap) | V8 check 5; envi-speech-to-text `llamacpp/mod.rs:63`; H `design-input-preprocessing.md` |
| 4 | The 20.8 s qualification fixture (332,160 samples) is above that cap. It never passed. It failed the CPU baseline as `Failure::Baseline`, nothing was saved, and Vulkan ASR could not turn on. An earlier version of this skill said it passed. That was wrong. Fixed by envi PR 661 (merged `592b898a`): qualification audio is cut with the app's own segmenter, 15 s window and 2 s overlap. (envi) | read-in-code | E PR 661 body, Cause 1 and Fix |
| 5 | Quickmt is not faster on Vulkan and uses about 3 times the RAM. A performance rejection is a fair result. | measured | V8 section 6 |
| 6 | A control that cannot fail proves nothing. Include a wrong-expected-text run that must exit 101, and a fallback run with a good GPU package that must exit 101. | measured | V8 section 2 "Controls" |
| 7 | An old memory note claimed cpu-dispatch cannot build with clang-cl. It built after the shared-runtime fix (envi PR 655), in 8 min 12 s. The note was corrected. Re-measure before you repeat a build claim. (envi) | measured | H `cpu-dispatch-default-report.md` |
| 8 | Static MSVC runtime with cpu-dispatch makes the build panic. (envi) | read-in-code | EM `build/mod.rs` |
| 9 | A pin goes stale on any change under `llama.cpp/` or `build/`. Docs-only files may change the hash. (envi) | read-in-code | H `cpu-dispatch-default-report.md` |
| 10 | One cargo target dir for several branches reuses artifacts. Check each log for a "Compiling" line. | measured | H `envi-cuda-rocm-report.md` |
| 11 | Ignored runtime DLLs are missing in a fresh worktree. (envi) | measured | H `envi-cuda-rocm-report.md` |
| 12 | Windows-only tests are invisible on Linux. Run them on Windows. | measured | V8 check 1 |
| 13 | The Vulkan cache stays off when its root sits under a folder with broad permissions. Use the user Temp. | measured | H `real-test-vulkan-windows-report.v1.md` |
| 14 | An Everyone-writable cache file is refused, so the second start imports 0 bytes. This is the intended result. | measured | H `real-test-vulkan-windows-report.v3.md` |
| 15 | The WSL disk file on D: only grows. Deleting files inside WSL does not free D:. `fstrim` returned about 1.4 GB of 773 GB. A full D: shuts WSL down. Compaction needs `wsl --shutdown` first, so plan it. Check D: free space before a build, and clean build targets as you go. | measured (D: free was 16 GB after a cleanup, 8.3 GB on 2026-12-09; the fstrim figure was reported in the 2026-12-09 session and not re-run), user-stated (full D:) | V8 final note; H `overnight-plan-2026-12-07.md`; `windows-from-wsl.md` "Disk rules" |
| 16 | A GitHub Actions run costs quota. macOS minutes count 10 times and Windows 2 times on private repos. Run workflows only for a release or after approval. | user-stated | M `github-actions-release-or-approved-only.md` |
| 17 | Pushing a PR branch whose diff matches a workflow path filter starts a run. Batch pushes. | user-stated | M `github-actions-release-or-approved-only.md` |
| 18 | Peak GPU memory on Intel comes from sampled Windows counters. It can miss a short peak. | inferred | V8 "Not measured" |
| 19 | Every llama.cpp model needs a base plus adapter plan, with "base only" as a config value. OCR is excluded because it uses ONNX. (envi) | user-stated | M `design-base-adapter-and-three-layer-naming.md` |
| 20 | ASR qualification time and gate. The deadline is derived from the schedule: 676 s, 710 s with the Vulkan cache (3 fixtures, 3 trials, cold and warm, 2 devices). Probe wall time was 237 to 246 s on a quiet host and 597 to 675 s on a busy one. The old 300 s fixed deadline failed on a busy host. A deadline overrun is a typed `Failure::Overrun`: it backs off (1 min, 5 min, 30 min, 2 h, 12 h) and saves nothing. The CPU baseline correctness gate has zero margin, 11 word errors of 45 against a limit of 11. (envi) | measured (probe on Iris Xe, not the real `qualify` entry point) | E PR 661 body, Results and Caveats |
