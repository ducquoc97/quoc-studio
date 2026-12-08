---
name: llamacpp
description: Use first for any llama.cpp or GGML work, such as building, native runs on Linux or Windows, caches, Vulkan, quantizing or speed. Routes to llamacpp-speed and llamacpp-quantize.
---

# llama.cpp and GGML

Entry point for llama.cpp and GGML work. Pick the row, follow that skill or file, then apply the facts below. Done when the work is in the chosen skill's output shape and every number you report carries a label.

## Where to go

| Situation | Go to |
|---|---|
| Make a model faster (ports, backends, profiling, deployment) | `../llamacpp-speed/SKILL.md` |
| Make a model smaller, convert to GGUF, calibrate, compare quality | `../llamacpp-quantize/SKILL.md` |
| Build, prebuilt archives, cpu-dispatch, MSVC runtime, OpenMP, native flags | `references/build.md` |
| Run or test on Windows from WSL | `references/windows-from-wsl.md` (and `../real-test/cross-os.md`) |
| Vulkan, device identity, pipeline cache, Iris Xe results, CUDA, ROCm | `references/vulkan.md` |
| Log metrics for a model test, or check a known pitfall | `references/test-and-pitfalls.md` |

## Facts to keep in mind

Labels: measured (a run produced the number), read-in-code (source or doc says so), inferred (reasoned, not run), user-stated. Evidence pointers are in the reference files.

- A prebuilt archive only saves build time. A miss falls back to a source build. (read-in-code)
- Any change under `llama.cpp/` or `build/` makes a pinned archive stale. Model files never do. (read-in-code)
- cpu-dispatch is an explicit build choice, not a default. It needs a shared MSVC runtime on Windows. (measured, read-in-code)
- `target-cpu=native` cannot be combined with cpu-dispatch or dynamic backends. (read-in-code)
- OpenMP is off by default and was never measured here. Measure first. (read-in-code, not measured)
- Cross builds with clang-cl and xwin prove the build, not native speed. See `../llamacpp-speed/SKILL.md`. (read-in-code)
- Vulkan on Iris Xe was faster for Q3, ASR and MiLMMT and not for quickmt. RAM was 2 to 3 times higher. (measured, one host)
- Vulkan cold versus warm cache load time is not isolated. Do not claim a cache effect without a run. (not measured)
- Discrete NVIDIA and AMD GPUs, CUDA and ROCm are not measured. (not measured)
- A performance verdict is never retried. Any retryable failure keeps the scan retryable. (read-in-code, measured at unit level)
- Host load changes CPU speed by 2 to 3 times. Compare CPU and GPU only in interleaved runs. (measured)
- Run GitHub Actions only for a release or after the user approves. Test locally. (user-stated)

## Output

State the chosen skill, the facts you used, and each label. Write "not measured" for anything you did not run.
