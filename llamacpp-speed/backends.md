# Backend choice

Detect the hardware first (`lscpu`, `nvidia-smi`, `vulkaninfo --summary`, `system_profiler SPDisplaysDataType`). Build each candidate in a fresh directory; disable competing backends, including Metal for Vulkan on Apple. For CPU comparisons disable native tuning (`-DGGML_NATIVE=OFF`), explicitly configure each ISA flag for the pinned llama.cpp version, verify every enabled ISA subset is supported by the CPU, and force and verify CPU-only execution. For GPU runs verify backend, device and intended layer offload in runtime logs. Compare the frozen workload using tokens per second for token workloads, or the agreed primary metric for audio and end-to-end workloads; freeze prefill, decode or combined phase and input and output counts across candidates. Pick the fastest candidate passing quality and memory gates. Ask the user when the hardware is unclear or a backend cannot be built.

| Backend | Use when | Build flag | Check |
|---|---|---|---|
| AVX2 | x86 CPU supporting all configured AVX2 build features | `-DGGML_NATIVE=OFF -DGGML_AVX2=ON` | Disable AVX512 and unsupported ISA features |
| AVX512 | CPU supporting every enabled AVX512 subset | `-DGGML_NATIVE=OFF -DGGML_AVX512=ON` | Disable unsupported subsets; can downclock |
| Vulkan | GPU with a Vulkan driver | `-DGGML_VULKAN=ON`; on Apple also `-DGGML_METAL=OFF` | Needs the shader compiler; compare with CPU |
| CUDA | NVIDIA GPU | `-DGGML_CUDA=ON` | Set `-ngl`; check VRAM fits the model |
| Metal | Apple silicon | default on macOS | Check unified memory fits the model |
