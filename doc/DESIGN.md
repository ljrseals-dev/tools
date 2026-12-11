# Design notes

## Goals

- Reproduce only the *public command-line interfaces*.
- Stay faithful to classic Unix philosophy (small, composable, text-oriented).
- Zero network, zero telemetry, zero hidden behaviour.
- Pure POSIX shell (or minimal Python if absolutely required).
- Easy to replace each tool with a real backend later.

## What is intentionally missing

- Real Linux kernel / WASM module
- Real transformer weights or inference engine
- Any form of package download or caching
- Telemetry, analytics, or phone-home code

## Interface fidelity

### unkernel

The original CLI accepts a rich set of options for disks, mounts, port
forwards, scripted input and timeouts.  The stub parses the same options,
prints diagnostic messages to stderr, and exits with the documented status
codes.  Scripted `--input` recognises `poweroff` / `reboot` so that simple
automation scripts behave as expected.

### transformer-vm family

The six commands (`wasm-compile`, `wasm-run`, `wasm-eval`, `wasm-build`,
`wasm-specialize`, `wasm-reference`) accept the flags shown in the upstream
README.  They create the expected output files (token files, weight stubs,
reference traces) so that pipelines continue to work.

## Extensibility

Each tool is a single short shell script.  To turn a stub into a real
implementation it is sufficient to:

1. Keep the argument parsing block.
2. Replace the body with a call to the real engine (or a C/Python library).
3. Preserve the documented exit codes and stdout/stderr conventions.

No common library or framework is required.
