---
name: llamacpp-quantize
description: Quantize a model for llama.cpp or GGML, including GGUF conversion, optional general calibration, mixed tensor precision, quality evaluation and cross-platform reproduction.
---

# Quantize a model for llama.cpp

Produce a reproducible quantized model meeting the user's quality, size, speed,
platform and resource constraints. Keep updates and output short; save detailed
logs as artifacts. Follow user instructions on runners, storage and publication.
Use `llamacpp-speed` when speed optimization is also requested.

## Establish the baseline

- Inspect model architecture, license, source revision, deployed runtime and
  conversion support. Pin the source, converter, llama.cpp and dependency
  revisions and input hashes. Preserve the original high-precision weights.
  Verify that the target runtime supports the GGUF architecture and tensors.
- Define target platforms, resource limits and quality gates from the request.
  Keep the model general: do not tune it to one language or task. If the user
  names a task or language, use it only as an evaluation gate. Freeze separate
  held-out inputs and record provenance, license, preprocessing and seeds.
  Measure the original or higher-precision baseline on the same evaluation set,
  integration path and hardware conditions.

## Quantize and select

Convert from the highest available suitable precision to a verified GGUF, then
inspect the actual tensors and metadata. Use the pinned tools' supported options;
do not assume quantization labels, tensor rules or imatrix formats are portable
across revisions. Avoid repeated quantization from a lower-precision output
unless explicitly evaluated. Preserve tied tensors and required high-precision
components. For multimodal models include projectors, encoders and codecs in
compatibility and quality checks.

Compare feasible quantization levels and per-tensor mixed precision. Do not use
calibration (an importance matrix) tuned to one language or task, and do not
tune tensor choices to one. Use an importance matrix only if the user asks for
it, and then build it from broad, mixed data that covers every language and
task the model supports; record that coverage, and keep it disjoint from the
held-out inputs. If the user asks for calibration tuned to one language or
task, decline and say why. Lower tensor error does not by
itself prove better quality. Compare candidates against the baseline
on held-out cases across the languages and tasks the model supports, including
edge cases and output completeness. Check that no language or task regresses
against the baseline beyond the gate. Perplexity alone does not prove downstream quality. Measure size,
end-to-end peak memory including children, and speed on the exact same model,
runtime and settings used for quality. Keep only candidates meeting all gates;
record failed trials and do not infer a winner from a different configuration.

## Cross-platform and delivery

Build and run conversion and inference on requested native Windows, macOS and
Linux targets and architectures when available. Check paths, runtime libraries,
endianness, CPU instructions and portable fallbacks. Cross-compilation, Wine or
emulation establishes only the behavior actually tested, not native performance
or quality. A GGUF file is portable only to runtimes supporting its architecture
and quantization types; verify each target. If native access is unavailable,
record the missing checks and do not claim cross-platform qualification.

Record the selected model in the project's autoresearch lane: source and runtime
pins, conversion and quantization commands, tensor overrides, imatrix identity
and its data coverage when used, seeds, checksums, evaluation evidence and
rebuild steps. Store code and manifests in the repo and large inputs and weights in the
designated artifact storage, with retrievable locations and SHA256. Verify after
upload and fresh download. Rebuild from the recorded inputs and test the result;
document any path-dependent metadata and distinguish byte and content hashes.
This record does not require starting an autoresearch runner. Respect privacy and authorization for publishing,
merging and deployment. Report the selected candidate, gates and limitations
concisely; never claim an unmeasured speed or quality result.
