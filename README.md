# unix-cli-tools

Portable command-line adapters for the pinned **Embedded Suite VMB1 stack VM**.

The historical command names are retained, but this project does not claim that
VMB1 is WebAssembly or a transformer-language runtime. The supported executable
format is the VMB1 image produced by the Embedded Suite assembler.

## Real capabilities

| Command | Behavior |
|---|---|
| `wasm-compile` | Assemble Embedded Suite `.asm` into a CRC-protected VMB1 image |
| `wasm-run` | Execute a VMB1 image using the Embedded Suite C simulator |
| `wasm-run --python` | Execute using the independent Python reference interpreter |
| `wasm-eval` | Run the Python reference interpreter |
| `wasm-reference` | Differentially compare C simulator and Python reference output/status |

## Explicitly unavailable capabilities

- `unkernel`: no Linux-in-WebAssembly kernel/runtime is included.
- `wasm-build`: no transformer/model weight-training backend is included.
- `wasm-specialize`: no Futamura projection or model-specialization backend is included.

Those commands return exit status 69 (service unavailable) rather than creating
fake artifacts or reporting simulated success.

## Backend and provenance

The real VMB1 implementation is included as a Git submodule:

- Repository: https://github.com/ljrseals-dev/embedded-suite
- Pinned commit: `9afeeb3963ed2d4d07a8cea15dcee9bf89a6b420`
- VM contract: `vendor/embedded-suite/docs/VM-SPEC.md`
- Upstream license: MIT; its LICENSE is retained with installed backend files.

Initialize it after cloning:

    git submodule update --init --recursive

You can override the backend location with `EMBEDDED_SUITE_DIR=/path/to/embedded-suite`.
The CLI never downloads code or models.

## Build and test

    make lint
    make
    make test

Install into a staging root:

    make install DESTDIR=/tmp/tools-stage PREFIX=/usr
    make uninstall DESTDIR=/tmp/tools-stage PREFIX=/usr

The build uses the host C compiler and Python 3. No network access is needed after
the repository and its pinned submodule have been cloned.

## VMB1 v1 instruction contract

- 256 stack cells, each signed 32-bit.
- `PUSH` consumes one unsigned byte and zero-extends it.
- `ADD` uses a signed 64-bit intermediate; signed 32-bit overflow is an error.
  Failed addition leaves both operands and the stack pointer unchanged.
- `PRINT` observes the top cell without popping it.
- Stack underflow/overflow, truncated operands, unknown opcodes, invalid state,
  and missing `HALT` are errors.
- Successful execution requires `HALT`.

The independent Python evaluator implements the published VMB1 v1 contract.
`wasm-reference` compares it against the C simulator; it does not claim a
mathematically independent specification or replace upstream VM tests.

## Integration boundaries

5-Senses remains the authority for its own VM and language semantics. This
adapter currently targets Embedded Suite VMB1 only; it does not silently connect
to the 5-Senses reasoning engine, the experimental offline LLM provider, or
Five-Nines. Those are distinct systems with different execution contracts.

No telemetry, package downloads, model downloads, remote execution, or automatic
updates are performed.

## Linux/KVM microVM backend (separate from unkernel)

microvm-run is the BRICKS-64 Linux/KVM launcher. It does not change
unkernel's Linux-in-WebAssembly contract and does not treat VMB1 as WASM.
See docs/BRICKS64-INTEGRATION.md for the pinned upstream revision, build
instructions, security boundaries and qualification limits.

Build BRICKS-64 separately on Linux:

    git clone https://github.com/ljrseals-dev/BRICKS-64-MicroVM.git vendor/bricks64-microvm
    git -C vendor/bricks64-microvm checkout 904df4ac44fe8d106b5dbd9ceaf02acd034a7a07
    make bricks64-build
    make bricks64-test

Launch only with operator-reviewed config, kernel/initrd artifacts and jail:

    microvm-run --config /etc/brick64/guest.conf --jail-root /var/lib/brick64/jail

The upstream kernel lock currently contains PIN_REQUIRED values, so this
integration does not build kernels or claim a boot-qualified guest.
