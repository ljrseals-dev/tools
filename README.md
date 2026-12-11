# unix-cli-tools

Minimal POSIX-shell command-line compatibility stubs for the public interfaces of unkernel and the transformer-vm command family.

**These commands are stubs, not execution engines.** They do not boot a kernel, compile source code, run a VM, perform graph evaluation, infer with weights, or build real model weights. A zero exit status means only that the stub accepted the request.

## Commands

- unkernel
- wasm-compile
- wasm-run
- wasm-eval
- wasm-build
- wasm-specialize
- wasm-reference

## Layout

- bin/: command wrappers
- tests/: local CLI contract tests
- doc/: architecture and integration boundaries
- man/: concise manual pages
- Makefile: check, test, staged install, and uninstall

There is currently no src/ backend in this repository. Do not infer a real compiler, VM, evaluator, kernel, or model implementation from the CLI names.

## Quick start

    make check
    make test
    PATH="$(pwd)/bin:$PATH"
    export PATH
    wasm-run --help

## Build and install

    make check
    make test
    make install PREFIX=/usr/local
    make uninstall PREFIX=/usr/local

For package staging, use make install DESTDIR=/path/to/stage PREFIX=/usr.

make check validates POSIX-shell syntax. make test exercises CLI contracts using temporary files. No compiler or network access is required.

## Integration policy

5-Senses remains the authority for VM instruction semantics. Five-Nines may be connected as an independent reference evaluator only after its input/output contract is specified and tested. These wrappers must not claim backend execution until a real backend is present, identified, and its exit status and outputs are verified.

## License

MIT. See LICENSE.
