# Record and deliver the selected model

Read when you record or publish a selected model.

Record the selected model in the project's autoresearch lane, or where the
project keeps its records: source and runtime
pins, conversion and quantization commands, tensor overrides, imatrix identity
and its data coverage when used, seeds, checksums, evaluation evidence and
rebuild steps. Store code and manifests in the repo and large inputs and weights in the
designated artifact storage, with retrievable locations and SHA256. Verify after
upload and fresh download. Rebuild from the recorded inputs and test the result;
document any path-dependent metadata and distinguish byte and content hashes.
This record does not require starting an autoresearch runner.
