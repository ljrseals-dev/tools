# Design notes

## Phase 1 contract

This repository provides POSIX-shell command-line compatibility stubs. A successful stub invocation means only that its arguments were accepted; it must never be reported as real compilation, inference, VM execution, graph evaluation, kernel boot, or weight generation.

## Boundaries

- bin/ contains public command wrappers and argument contracts.
- Real compiler, VM, evaluator, kernel, and model backends are not present here.
- A future backend must be explicitly configured and propagate its real exit status.
- 5-Senses owns authoritative VM instruction semantics and correctness tests.
- Five-Nines may supply independent reference evaluation only through a separately validated adapter. Neither dependency is assumed to exist here.
- No implicit network, package downloads, telemetry, or remote execution.

## Shell and filesystem rules

- Scripts use /bin/sh semantics and set -eu; Bash-only syntax is not allowed.
- Preserve each command-line argument as one argument.
- Missing explicit input files and unsupported options fail with non-zero status.
- Output-producing commands must not silently overwrite existing files.
- Diagnostics go to stderr; data/results go to stdout.
- Installation is staged under DESTDIR and removes only known tool names.
- make check performs syntax validation; make test runs local contract tests.

## Exit-status policy

- 0: requested stub interface operation accepted; no real engine work implied.
- 1: input or filesystem operation failed.
- 2: invalid command-line usage.
- Existing unkernel documented guest status codes remain separate and are not redefined by this phase.

## Next integration gate

Before connecting a real engine, define a versioned token format, arithmetic semantics, malformed-instruction behavior, stack limits, deterministic output, and explicit backend identity. VM correctness must pass independently before any CLI wrapper may claim execution.
