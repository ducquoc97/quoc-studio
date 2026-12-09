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

Labels: measured (a run produced the number), read-in-code (source or doc says so), inferred (reasoned, not run), user-stated. Evidence pointers are in the reference files. The tag `envi` marks a fact that holds only for the envi and envi-models repos. Other llama.cpp work should treat it as an example.

- A prebuilt archive only saves build time. A miss falls back to a source build. (read-in-code, envi)
- Any change under `llama.cpp/` or `build/` makes a pinned archive stale. Model files never do. (read-in-code, envi)
- cpu-dispatch is the default build in envi-models (ADR 0014, PR 180, merged). Opt out with `--no-default-features`. Metal with dispatch is refused at compile time. It needs a shared MSVC runtime on Windows. (read-in-code, measured, envi)
- The envi app side of that default (envi PR 669) is a draft, pending a real deploy retest. The Linux app deploy stays static. (read-in-code, envi)
- `target-cpu=native` cannot be combined with cpu-dispatch or dynamic backends. (read-in-code)
- OpenMP is off by default and was never measured here. Measure first. (read-in-code, not measured)
- Cross builds with clang-cl and xwin prove the build, not native speed. See `../llamacpp-speed/SKILL.md`. (read-in-code)
- Vulkan on Iris Xe was faster for Q3, ASR and MiLMMT and not for quickmt. RAM was 2 to 3 times higher. (measured, one host, envi)
- Vulkan cold versus warm cache load time is not isolated. Do not claim a cache effect without a run. (not measured)
- CUDA, ROCm (envi PRs 657 to 659) and Metal (envi-models 173, envi 660) are merged but closed by switches. Discrete GPUs and Macs are not measured. (read-in-code, not measured, envi)
- A performance verdict is never retried. Any retryable failure keeps the scan retryable. (read-in-code, measured at unit level, envi)
- Host load changes CPU speed by 2 to 3 times. Compare CPU and GPU only in interleaved runs. (measured)
- A full D: drive shuts WSL down, and deleting files inside WSL does not free D:. See pitfall 15. (measured, user-stated)
- Run GitHub Actions only for a release or after the user approves. Test locally. (user-stated)

## Output

State the chosen skill, the facts you used, and each label. Write "not measured" for anything you did not run.
