---
name: llamacpp-speed
description: Autonomously optimize a model's inference speed with llama.cpp or GGML, including ports, quantization, profiling, quality checks and reproducible deployment.
---

# Optimize a model with llama.cpp

Deliver a measured, reproducible model and runtime within the user's speed,
quality, platform, resource and delivery constraints. Keep updates and final
reports short. Save detailed logs to artifacts; show only evidence needed to
make a decision. Limit tool output and inspect detailed logs only when needed.

## Contract and baseline

- Inspect project instructions, model architecture and license, existing
  implementation, pinned runtime and deployment interface. Compare existing
  kernels before assuming a port is faster. Pin source revisions
  and model checksums; identify required components such as codecs and G2P.
- Derive target hardware, OS, threads, metric, baseline, quality gates and
  delivery from the request. Default to cross-OS (Linux, macOS, Windows): the
  host OS is where you work, not the only target. Optimize for one OS only when
  the user says so. Ask only for essential missing gates while working
  on independent steps. Do not carry limits or model-specific decisions from
  a previous task. Preserve original inputs and voice conditioning unless the
  user approves changes.
- Freeze representative and held-out inputs, including source and license.
  Record seeds, hardware, software, configuration and output validation.
  Measure the original implementation and a working llama.cpp baseline on the
  same workload. Include preprocessing and output generation, cold and warm
  latency, output length and per-request distribution. RTF is elapsed synthesis
  time divided by generated audio duration. Check raw outputs and termination
  limits for truncation; a shorter or incomplete result can look faster.

## Experiment loop

Use the `optimize-performance` skill (`../optimize-performance/SKILL.md`) for the loop: profile each step, work the
slowest first, and report any change outside the agreed quality gates. Below are the
llama.cpp specifics. Consider quantization,
mixed precision, batching, caching, graph reuse and CPU kernels as appropriate.

Pick the backend (AVX2, AVX512, Vulkan, CUDA, Metal) by tokens per second for
token workloads or the agreed primary metric for audio and end-to-end workloads,
among candidates passing quality and memory gates; see `backends.md`.

Bind speed, quality and end-to-end peak memory, including child processes, to
the same model, runtime, settings and integration path. Test representative
workloads and applicable languages and CPU backends; a single matching output
is insufficient.
Keep a change only when speed and agreed quality gates pass. Compare against a
higher-precision or original reference; automatic audio scores do not replace
listening. Record failed and inconclusive trials. Continue until the target and
quality gates pass or progress is blocked. Report unproven gates honestly.

If autoresearch is requested, use `autoresearch-create` only when its runner,
hooks and stop behavior meet the user's contract. Stop requests and quality and
resource gates override loop defaults. If runners are prohibited or incompatible,
run and record experiments locally without one. Before starting a loop, inspect
cleanup and hooks, isolate it in a task worktree with no unrelated changes, and
keep valuable untracked inputs outside it: the existing runner can reset tracked
files and delete untracked files when discarding experiments.

## Deliver and verify

- Use portable native source and OS-specific adapters as needed. Unless the
  user limited the OS, every kept change must work on Linux, macOS and Windows.
  Before keeping a change, write down how each OS gets it (for example an AVX2
  kernel needs a NEON path for Apple silicon and MSVC/clang-cl support on
  Windows, or a safe fallback). A host-only win is a candidate, not a result:
  report it as partial, with the other OS gates marked unproven, and do not merge
  it as the final optimization. Build and run on each target OS when available; cross-build, Wine and emulation
  do not prove native performance. Report untested targets and CPU requirements.
- Keep source, exact pins, conversion/build recipe, corpus and checksums in the
  project; keep large artifacts in its designated storage. For a single-patch
  delivery, apply it to the exact pinned tree and verify nested patches and output.
  Distinguish runtime code from SDK registration.
- Verify SHA256 after uploading and downloading artifacts. Respect private
  visibility and user authorization for publishing, merge and deployment.
  Rebuild and run the final artifact, check quality and report the candidate,
  baseline, conditions and remaining platform or integration gaps. Never claim a
  universal or per-request target from an aggregate or a single favorable run.
