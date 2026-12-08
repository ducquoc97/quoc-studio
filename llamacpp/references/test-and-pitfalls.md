# Test metrics and known pitfalls

Read before you write a model test brief or report a llama.cpp result. Labels and evidence ids are as in `build.md`. `V8` is `H/real-test-envi-vulkan-report-v8.md` and `W` is `H/real-test-envi-windows-report-v6.md`. The general test method is `../../real-test/SKILL.md`. Speed method is `../../llamacpp-speed/SKILL.md`.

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

| # | Pitfall | Evidence |
|---|---|---|
| 1 | Host load changes CPU speed by 2 to 3 times. Compare only interleaved runs. | V8 intro; W "Metrics" |
| 2 | A shorter or incomplete output can look faster. Check raw output and termination limits. | `../../llamacpp-speed/SKILL.md` |
| 3 | A single Qwen3-ASR request of 61 s fails with exit 101. The engine caps one request at 240,000 samples (15 s). Product code splits audio into 15 s windows. | V8 check 5; H `design-input-preprocessing.md` (read-in-code) |
| 4 | The 20.8 s qualification fixture is above that cap and still passes. Reading did not explain it. Open. | H `design-input-preprocessing.md` |
| 5 | Quickmt is not faster on Vulkan and uses about 3 times the RAM. A performance rejection is a fair result. | V8 section 6 |
| 6 | A control that cannot fail proves nothing. Include a wrong-expected-text run that must exit 101, and a fallback run with a good GPU package that must exit 101. | V8 section 2 "Controls" |
| 7 | An old note claimed cpu-dispatch cannot build with clang-cl. It can. Re-measure before you repeat a build claim. | H `cpu-dispatch-default-report.md` |
| 8 | Static MSVC runtime with cpu-dispatch makes the build panic. | EM `build/mod.rs` |
| 9 | A pin goes stale on any change under `llama.cpp/` or `build/`. Docs-only files may change the hash. | H `cpu-dispatch-default-report.md` |
| 10 | One cargo target dir for several branches reuses artifacts. Check each log for a "Compiling" line. | H `envi-cuda-rocm-report.md` |
| 11 | Ignored runtime DLLs are missing in a fresh worktree. | H `envi-cuda-rocm-report.md` |
| 12 | Windows-only tests are invisible on Linux. Run them on Windows. | V8 check 1 |
| 13 | The Vulkan cache stays off when its root sits under a folder with broad permissions. Use the user Temp. | H `real-test-vulkan-windows-report.v1.md` |
| 14 | An Everyone-writable cache file is refused, so the second start imports 0 bytes. This is the intended result. | H `real-test-vulkan-windows-report.v3.md` |
| 15 | A full D: drive shuts WSL down. | H `overnight-plan-2026-12-07.md` (user-stated) |
| 16 | A GitHub Actions run costs quota. macOS minutes count 10 times and Windows 2 times on private repos. Run workflows only for a release or after approval. | M `github-actions-release-or-approved-only.md` |
| 17 | Pushing a PR branch whose diff matches a workflow path filter starts a run. Batch pushes. | M `github-actions-release-or-approved-only.md` |
| 18 | Peak GPU memory on Intel comes from sampled Windows counters. It can miss a short peak. | V8 "Not measured" (inferred for the miss) |
| 19 | Every llama.cpp model needs a base plus adapter plan, with "base only" as a config value. OCR is excluded because it uses ONNX. | M `design-base-adapter-and-three-layer-naming.md` (user decision) |
