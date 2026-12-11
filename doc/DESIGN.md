# Design and integration contract

## Supported backend

The only executable backend in this repository is the pinned Embedded Suite
VMB1 stack VM, checked out at 9afeeb3963ed2d4d07a8cea15dcee9bf89a6b420. The CLI names are historical.
VMB1 is a custom bytecode format, not WebAssembly.

## Command ownership

- `wasm-compile`: delegates assembly and VMB1 image creation to the pinned
  `host/compiler.py`.
- `wasm-run`: delegates execution to the pinned C firmware simulator.
- `wasm-eval`: executes the same published VMB1 v1 semantics in a Python
  reference implementation.
- `wasm-reference`: compares VM output and exit status from the C simulator
  with the Python reference implementation.
- `unkernel`, `wasm-build`, and `wasm-specialize`: fail closed with status 69
  until their actual backends are supplied.

## VM v1 semantics

The normative contract is `vendor/embedded-suite/docs/VM-SPEC.md`.
The reference implementation checks VMB1 magic, version, payload length,
CRC-32, opcode validity, stack bounds, immediate availability, arithmetic
overflow, and explicit HALT termination.

ADD uses signed 32-bit operands and a signed 64-bit intermediate. Overflow
raises an error without mutating the two operand cells or stack pointer.
PUSH zero-extends its unsigned byte operand. PRINT is non-destructive.

## Filesystem and process safety

- Preserve each argument as one argument; no whitespace-delimited path lists.
- Never overwrite compiler outputs.
- Use a temporary output in the destination directory, then link it into place
  without clobbering an existing target.
- No shell command strings are evaluated.
- The C simulator receives the input image only through SIM_FLASH.
- No network, downloads, telemetry, or implicit provider fallback.

## Installation

The Makefile builds the pinned backend and installs the simulator, assembler,
Python reference evaluator, and command wrappers under BINDIR/LIBDIR.
Uninstall removes only known installed paths and retains unrelated files.

## Qualification limits

Host C simulator and reference-evaluator parity do not qualify physical
microcontroller hardware. No Linux kernel, real WASM runtime, model trainer,
transformer inference engine, or model-specialization backend is included.
