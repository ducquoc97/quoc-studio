# Build and cache on Linux and Windows

Read when you build llama.cpp natively, pin a prebuilt archive, or change CPU flags. Speed and backend choice stay in `../../llamacpp-speed/SKILL.md` and `../../llamacpp-speed/backends.md`. This file holds only what they do not.

Labels: measured, read-in-code, inferred, user-stated. Evidence ids:

- `EM` is the envi-models repo, vendored crate `vendor/llama-cpp-sys-2`.
- `H` is `~/.claude/handoffs` and `M` is `~/.claude/projects/-home-willnguyen-Developer/memory`. Both exist on the user's machine only.
- `E` is the envi repo.

EM paths were read at envi-models main `5052d4d1`. Line numbers move between branches, so pointers name files and functions.

## Prebuilt archives

| Fact | Label | Evidence |
|---|---|---|
| Archives sit in a private Hugging Face bucket, one object per SHA-256, pinned in `prebuilt.lock.json`. The SHA-256 is checked before unpacking. | read-in-code | EM `ENVI_PATCHES.md` section "Prebuilt native build" |
| The key is a hash of the llama.cpp tree, `build/`, `build.rs`, target, profile, Cargo features and CMake and compiler env variables. Any other change builds from source. | read-in-code | same |
| CUDA, ROCm, Vulkan, Metal, OpenCL, MKL, OpenMP, system or dynamic ggml, and Android always build from source. | read-in-code | same |
| Flavor `native` is CI (MSVC, Apple clang) and Linux built in the release builder image. Flavor `cross` is Windows built from WSL. `lock --replace` replaces only the same flavor. | read-in-code | M `prebuilt-llama-cache-architecture.md`; EM `ENVI_PATCHES.md` |
| Linux archives use the release builder image, the oldest supported toolchain, because newer toolchains link older C++ objects but not the reverse. | read-in-code | EM `ENVI_PATCHES.md` |
| Apple silicon has no archive. A source build takes about 1 minute. | earlier session note, not re-measured | M `prebuilt-llama-cache-architecture.md` |

| Variable | Effect |
|---|---|
| `ENVI_LLAMA_PREBUILT=off` | Never look for an archive |
| `ENVI_LLAMA_PREBUILT=require` | Fail instead of falling back to a source build |
| `ENVI_LLAMA_PREBUILT_FILE=<archive>` | Use this archive. Its key must match. No lock entry needed. |
| `ENVI_LLAMA_PREBUILT_CACHE=<dir>` | Download cache. Default `~/.cache/envi-assets/llama-prebuilt`. |

A download needs the `hf` CLI and `HF_TOKEN`. A failed download only costs a source build (read-in-code).

## Build times (measured, host shared with another heavy job)

Load average was 10 to 20 on 12 cores, so read these as orders of magnitude. Source: H `cpu-dispatch-default-report.md`.

| Run | Wall time |
|---|---|
| Linux source build, default | 4 min 48 s |
| Linux source build, cpu-dispatch plus fixture | 5 min 31 s |
| Windows cross pack, default, cold target | 3 min 27 s |
| Windows cross pack, cpu-dispatch, cold target | 8 min 12 s |
| Windows cross pack, cpu-dispatch, repack | 8 min 1 s |
| Consuming build with a local archive (CMake skipped) | 59 s |
| Consuming build, empty cache, download from bucket | 1 min 46 s |
| Windows app check, clang-cl and xwin (PR 656 round 3) | 10 min 50 s |
| Windows app test build only, clang-cl and xwin (round 3, round 4) | 24 min 33 s, 13 min 36 s |

An archive turns a 5 to 8 minute build into 1 to 2 minutes. An earlier session noted "cold CMake about 8 minutes, archive about 1 minute" (M, not re-measured).

## cpu-dispatch

| Item | Fact | Label |
|---|---|---|
| What | `GGML_BACKEND_DL` plus `GGML_CPU_ALL_VARIANTS` build several CPU modules. The app admits one at run time. Variants come from `release/targets.toml`. | read-in-code (EM `build/dispatch/CMakeLists.txt`, `build/dispatch.rs`) |
| Windows size | 3 CPU DLLs (x64, haswell, alderlake). 14,757,184 bytes against 13,744,938 for the default pack. | measured |
| Why | Q3 Lookup kernels need an AVX2, F16C and FMA module. A module without them keeps the dense graph. | read-in-code (EM `ENVI_PATCHES.md`) |
| Default | No. The runtime crate depends on sys with `default-features = false`. Dispatch refuses every native call until an app-admitted CPU package is initialized. | read-in-code (H `cpu-dispatch-default-report.md`) |
| Opt in | `npm run pack:llama:windows -- --features cpu-dispatch` in the app repo, or `--features cpu-dispatch` in envi-models. | read-in-code |
| Linux probe | Haswell module selected, replay deterministic, same output with `ENVI_Q3_LOOKUP=off`, an unadmitted process got a typed error. | measured (13.4 s lookup, 11.1 s off under heavy load, not a benchmark) |

## Cross build with clang-cl and xwin, or native MSVC

| Fact | Label | Evidence |
|---|---|---|
| WSL builds Windows targets with clang-cl, lld-link and the xwin SDK. CI uses MSVC. Their archive keys differ, so the archives are not interchangeable. | read-in-code | EM `ENVI_PATCHES.md` |
| A cross build proves the build and the compile. It does not prove native speed. Run on Windows. | read-in-code | `../../llamacpp-speed/SKILL.md` "Deliver and verify" |
| An old note said cpu-dispatch does not build under clang-cl because of an AVX-VNNI flag. The real first failure was the static runtime check. After the fix it built. Trust the measured run. | measured | H `cpu-dispatch-default-report.md`; M note is stale |

## Shared MSVC runtime

- With `cpu-dispatch` on MSVC, `build.rs` panics when `LLAMA_STATIC_CRT=1` or the Rust `crt-static` feature is on. (read-in-code, EM `build/mod.rs`, message "Windows CPU dispatch requires a shared MSVC runtime")
- The dispatch CMake sets `MultiThreadedDLL` so llama and ggml share one runtime. (read-in-code, EM `build/dispatch/CMakeLists.txt`)
- The Windows deploy uses a static runtime, so it cannot take cpu-dispatch today. (read-in-code, per H `cpu-dispatch-default-report.md`)
- Another machine must match: same Rust target, features `mtmd` and `cpu-dispatch`, `LLAMA_STATIC_CRT` unset, same toolchain file and CMake and compiler variables, or the key differs and the archive is skipped. (read-in-code)

## OpenMP

| Fact | Label | Evidence |
|---|---|---|
| The sys crate feature `openmp` is not default (`default = ["common"]`). Without it `GGML_OPENMP` is `OFF`. | read-in-code | EM `Cargo.toml`, `build/mod.rs` (the `GGML_OPENMP` define) |
| No archive covers an OpenMP build. | read-in-code | EM `ENVI_PATCHES.md` |
| The worker exits without exit handlers (`_exit` on Unix, `TerminateProcess` on Windows). Exit handlers of llama.cpp, ONNX Runtime or OpenMP can wait forever on native threads. | read-in-code | E `docs/adr/0074-run-each-engine-on-an-inference-host-chosen-by-one-plan.md` |
| No run compares OpenMP on and off, and no run reproduced an exit hang. | not measured | searched EM and H |
| A separate reviewed NeMo bridge sets `OMP_NUM_THREADS` and `KMP_BLOCKTIME`. That is another runtime, not ggml. | read-in-code | EM `crates/envi-tts/src/magpie/profile.rs` tests |

Rule. Measure OpenMP with `../../llamacpp-speed/SKILL.md` on the same model and threads, and run the worker exit path before you ship it.

## CPU flags

| Hazard | Fact | Label |
|---|---|---|
| `target-cpu=native` with `cpu-dispatch` or `dynamic-backends` | The build panics. | read-in-code (EM `build/cpu.rs`, message "incompatible with portable dynamic CPU backends") |
| `GGML_NATIVE=OFF` alone | The crate sets every ISA option explicitly because upstream leaves several on. | read-in-code (EM `build/cpu.rs` comment) |
| A native binary on another CPU | It can fault on missing instructions. | inferred |
| MinGW (windows-gnu) with AVX | The crate adds `-mprefer-vector-width=128` for 16-byte stack alignment. | read-in-code (EM `build/cpu.rs`) |

## Refusals

- `cpu-dispatch` with `dynamic-link` or `system-ggml` panics: "cpu-dispatch owns mixed native linkage". (read-in-code, EM `build/dispatch.rs`)
- `cpu-dispatch` on a target missing from `release/targets.toml` panics. (read-in-code, same file)
- `dynamic-backends` is `dynamic-link` plus `GGML_BACKEND_DL` and `GGML_CPU_ALL_VARIANTS`. (read-in-code, EM `Cargo.toml`, `build/mod.rs` (the `dynamic-backends` block))

## Pins go stale

- A pin changes with any edit under `llama.cpp/` or `build/`. Docs-only files can change the tree hash too. Follow-up noted, not done. (read-in-code, H `cpu-dispatch-default-report.md`)
- Linux pins on main were probably stale at that time. Not repacked. (inferred)
- llama.cpp in envi-models was ggml 0.24.0, about 6 weeks behind upstream b13026 on 2026-12-06. (earlier session note, M, not re-checked)
