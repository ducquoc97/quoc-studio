# Vulkan, CUDA and ROCm

Read when you enable a GPU backend or judge a GPU result. Backend choice and the build flags are in `../../llamacpp-speed/backends.md`. Labels and evidence ids are as in `build.md`. Most of this file is `envi` specific (the envi and envi-models repos). `V8` is `H/real-test-envi-vulkan-report-v8.md`. `VK` is the folder `ggml/src/ggml-vulkan` inside the vendored llama.cpp at envi-models main `5052d4d1`. External links are marked "external, not verified here".

## Device identity (envi-models PR 153, merged)

| Fact | Label | Evidence |
|---|---|---|
| The exported function `envi_ggml_vk_device_uuid_v2` returns the 16-byte `deviceUUID` from `VkPhysicalDeviceIDProperties`. | read-in-code | VK `ggml-vulkan/identity.cpp` |
| The pipeline cache starts only when the caller passes a UUID that equals the live device UUID and is not all zero. | read-in-code | VK `ggml-vulkan/pipeline-cache.cpp`, `ggml_vk_pipeline_cache_init` |
| Vendor and device id alone cannot tell two identical GPUs apart. The UUID can. | inferred | Vulkan field meaning, see below |
| CUDA and ROCm identity is bound to a vendor PCI bus plus UUID in envi PR 657 (merged `cdcd553a`). The backends stay closed, see "CUDA, ROCm and Metal". | read-in-code | E PR 657; H `envi-cuda-rocm-report.md` |

## Pipeline cache (envi-models PR 155, merged)

| Item | Fact | Label |
|---|---|---|
| Env variables | `MAVOSLING_LLAMA_VULKAN_CACHE_DIR`, `_CACHE_KEY` (64 lowercase hex), `_DEVICE_UUID` (32 hex), `_CACHE_DIAGNOSTICS=1`. | read-in-code |
| Files | `<key>-<uuid>.vkpc` plus a `.ready` marker. Entry limit 64 MiB, folder limit 512 MiB, lock wait 2 s. Oldest entries are pruned. | read-in-code |
| Load | The header must match the live `vendorID`, `deviceID` and `pipelineCacheUUID`. The marker must match the data. The marker is deleted on load, so a crash mid-run leaves no marker and the next start ignores the entry. | read-in-code |
| Save | At backend free and device destroy. It merges with what is on disk, writes a temp file, renames it, then writes the marker. It saves nothing if the load failed or no pipeline was created. | read-in-code |
| Diagnostics | With diagnostics on, stderr shows `loaded_bytes`, `pipeline_creates`, `application_hits`, `saved_bytes`. | read-in-code |
| Scope | Vulkan only. CUDA and ROCm rely on driver caches unless someone measures. | read-in-code, inferred |

Vulkan header meaning, external, not verified here (docs.vulkan.org `VkPipelineCacheHeaderVersionOne`): the three header fields copy the device properties and identify the device the cache came from. The page does not say what an implementation must do on mismatch.

## Identity and permission checks

| Platform | Check | Label |
|---|---|---|
| POSIX | Every ancestor of the root is owned by root or the current user and is not group or other writable (unless sticky). The root is owned by the current user and is forced to mode 0700. Files must be regular, one link, owned by the current user, opened without following symlinks. | read-in-code (VK `pipeline-cache.cpp`, `private_ancestors`, `read_file`) |
| Windows | Every ancestor is opened without following reparse points. The owner must be the current user (root) or SYSTEM, Administrators or the installer SID. Only those SIDs may hold write rights in the DACL. | read-in-code (VK `pipeline-cache/platform.h`, `safe_windows_directory`) |

| Run on Iris Xe, Windows | Result | Label |
|---|---|---|
| First start, then second start | persisted 974,004 bytes, then imported 1,165,044 bytes | measured (H `real-test-vulkan-windows-report.v3.md`) |
| Everyone-write granted on cache files every 20 ms | second start imported 0 bytes, worker still passed its fixture | measured (same) |
| Same check against the old module | old module imported the Everyone-writable cache | measured (H `real-test-vulkan-windows-report.v1.md`) |
| Cache root under `C:\dev` | cache not enabled | measured (v1 side finding) |

Time was not recorded in these runs. They show that the cache imports and rejects, not that it saves seconds.

## Cold versus warm load on Iris Xe

The user remarked that Vulkan on Iris Xe is slow at first, perhaps from shader or pipeline cache setup. This is what exists.

| Measured in V8 (launch time of the worker, ms) | CPU | Vulkan |
|---|---|---|
| Q3, 4 launches over 2 process runs | 5,423 to 7,327 | 4,194 to 8,594 |
| MiLMMT | 2,420 to 2,670 | 4,140 to 5,290 |
| quickmt | 1,130 to 1,800 | 2,000 to 2,830 |

| Q3 Vulkan, same worker, round 1 then round 2 (completion s) | Values |
|---|---|
| Run 1, load 0 | 7.76 then 7.61 |
| Run 1, load 1 | 6.58 then 6.77 |
| Run 2, load 0 | 6.11 then 6.99 |
| Run 2, load 1 | 7.31 then 7.38 |

Source: V8 and `real-test-logs-envi/v8-656/q3.log`. Key points.

- Vulkan launch is slower than CPU for MiLMMT and quickmt. It is not slower for Q3. (measured)
- The slowest Q3 Vulkan launch (8,594 ms) ran in a process run that started at host load 100 percent. The fastest (4,194 ms) ran in a process run that started at 17 percent. Host load was sampled once before each process run, not during it. Load, not cache, may explain the gap. (measured, confounded; `v8-656/q3.log` sections 2a and 2b)
- Inside a worker, the second round is not consistently faster than the first. So there is no clear first request penalty for Q3. (measured)
- Pipelines compile on first use, through `ggml_pipeline_request_descriptor_sets`. Shader cost can land in the first request that uses an operation. (read-in-code, not traced end to end)
- V8 did not record the cache variables or `imported_bytes`. The cache state is unknown. The cold versus warm cache effect is not isolated. (not measured)
- External, not verified here. Mesa keeps its own on-disk shader cache by default (`MESA_SHADER_CACHE_DIR`, `MESA_SHADER_CACHE_DISABLE`, default 1 GB), documented at docs.mesa3d.org/envvars.html. Whether the Windows Intel driver does the same was not checked.

To isolate it, run one worker three times with a fresh cache folder, then twice with the persisted one. Set diagnostics on, log `loaded_bytes` and `application_hits`, log host load, and report launch time and the first request time separately.

## Iris Xe results (V8, Windows 11, i7-1355U, shared memory)

| Model | CPU speed | Vulkan speed | Peak RAM CPU, Vulkan | Peak shared GPU memory | Output |
|---|---|---|---|---|---|
| Q3 lookup, whole request tok/s median | 4.38 | 8.01 | 679 MB, 1,454 to 1,503 MB | 706 MB | identical hash |
| Q3 decode only tok/s median | 9.98 | 17.12 | same | same | same |
| Qwen3-ASR RTF (6 chunks) | 1.12 and 1.51 | 0.39 and 0.44 | 773 MB, 1,530 MB | 815 MB | WER 3.4 percent both |
| MiLMMT ms per sentence | 3,934 | 2,248 | 506 MB, 1,112 MB | 554 MB | identical |
| quickmt en-vi ms per sentence | 320 | 335 | 136 MB, 428 to 468 MB | 174 to 243 MB | identical |

Key points. All measured, one host, one run set. Host load before each run ranged from 0 to 100 percent, and 62 of 74 logged runs started at 60 or above (`v8-656/*.log`). The V8 report intro says 60 to 100 percent in every timing run. The logs show a wider range.

- GPU was faster for Q3 (about 1.8 times), ASR (3 to 4 times) and MiLMMT (1.75 times). It was not faster for quickmt.
- RAM was 2 to 3 times higher on Vulkan. Iris Xe has no dedicated memory, so the GPU memory counts against the shared pool.
- Peak GPU memory came from Windows "GPU Process Memory" counters sampled about once a second.
- Not measured. A discrete GPU, an idle host, and TTS (waived by the user).

## Performance gate and typed failures (envi PR 656, merged)

| Rule | Label | Evidence |
|---|---|---|
| Qualification measures CPU against GPU on fixtures at run time. A slow GPU gets a Performance verdict and is rejected. | read-in-code | H `envi-vulkan-fix-round1-report.md` |
| One enum `Failure` (Download, TransferIntegrity, Integrity, Qualification, TimedOut, Performance, Preparation, Baseline) feeds one `verdict()` table for reason, retryable and survives-retry. The ASR side also has `Failure::Overrun` for a deadline overrun (envi PR 661, merged `592b898a`). It backs off and saves nothing. | read-in-code | H `envi-vulkan-fix-round3-report.md`; E `src-tauri/src/desktop/runtime/media/asr/failure.rs` |
| `scan_status(&[Failure])` is retryable if any device failure is retryable. Only a Performance verdict is final. The result does not depend on device order. | read-in-code, measured at unit level on Windows | H `escalate-656-retry.md`, V8 check 4 |
| A retry clears everything except Performance rejections. | read-in-code | round 1 and round 3 reports |
| A failed CPU baseline saves nothing as a GPU rejection. | read-in-code | round 3 report |
| ASR backoff steps are 1 min, 5 min, 30 min, 2 h, 12 h. Translation keeps a separate 60 s timer. | read-in-code | rounds 1 and 3 |

Why. The old code let the last device decide, so a slow GPU 1 followed by a failed download on GPU 2 was never retried. The fix made the failure a typed list, not a flag that each device overwrites.

Not run. The backoff timer, a real download failure and the app launch were not driven. (V8 "Not measured")

## CUDA, ROCm and Metal (envi)

State on 2026-12-09, read on envi main.

| Item | Merged | Still closed | Label |
|---|---|---|---|
| CUDA and ROCm: PRs 657 (`cdcd553a`), 658 (`a9a63ddd`), 659 (`00bd3fe5`) | yes | Switched off at device admission by `NATIVE_CONTEXT_IDENTITY = false` in `family/llama/mod.rs`. The Worker cannot yet read the GPU identity from the native context that runs the model, so it refuses every CUDA and ROCm device. No working GPU inference. | read-in-code |
| Metal: envi-models PR 173 (`5c7826cb`, registry id export and `metal-module`) and envi PR 660 (`e706c7f2`, device probe) | yes | Closed by `METAL_CONTEXT_IDENTITY = false`. Apple silicon only, and an Intel Mac stays on CPU. The Worker cannot yet run a model on Metal. | read-in-code |
| Metal steps E2 (worker and built-in module), E3 (controller), E4 (release data) | no open PR | Open | read-in-code (H `envi-metal-plan.md`; `gh pr list` on 2026-12-09 shows only 660 for Metal) |
| `GGML_CUDA` and `GGML_HIP` workers | not built (no CUDA toolkit or ROCm SDK on the host) | | measured |
| Linux and Windows crate tests and compile checks on the three CUDA and ROCm heads, no GPU | ran | | measured |
| Real GPU, driver UUID calls, speed, memory, quality, RTF, fallback with a bad package, and anything on a Mac | not run | | not measured |
