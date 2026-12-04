# Backend choice

Detect the hardware first (`lscpu`, `nvidia-smi`, `vulkaninfo --summary`, `system_profiler SPDisplaysDataType`). Build one binary per candidate that exists. Measure tokens per second on the frozen workload for each, then pick the fastest one that passes the quality gate. Ask the user when the hardware is unclear or a backend cannot be built.

| Backend | Use when | Build flag | Check |
|---|---|---|---|
| AVX2 | x86 CPU with avx2 in `lscpu` | default CPU build | Baseline for any x86 host |
| AVX512 | avx512 flags present | `-DGGML_AVX512=ON` | Can downclock; keep only if faster |
| Vulkan | GPU with a Vulkan driver | `-DGGML_VULKAN=ON` | Needs the shader compiler; compare with CPU |
| CUDA | NVIDIA GPU | `-DGGML_CUDA=ON` | Set `-ngl`; check VRAM fits the model |
| Metal | Apple silicon | default on macOS | Check unified memory fits the model |
