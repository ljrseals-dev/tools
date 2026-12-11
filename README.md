# unix-cli-tools

Minimal, pure command-line reimplementations of the essential public interfaces of:

1. **unkernel** CLI (`npx unkernel` style)
2. **transformer-vm** tools (`wasm-run`, `wasm-compile`, `wasm-eval`, `wasm-build`, `wasm-specialize`, `wasm-reference`)

These are **stubs / reference implementations**. They demonstrate the expected command-line behaviour, argument parsing, exit codes, and text output so that real backends can later be dropped in. They follow classic Unix philosophy:

- Do one thing well
- Text in / text out
- Easy to pipe and script
- No telemetry, no analytics, no network calls by default
- No hidden behaviour
- Prefer pure POSIX shell or minimal Python

## Layout

```
unix-cli-tools/
├── bin/                 # Installable scripts (the tools)
├── man/                 # Short man-page style docs
├── src/                 # Optional C helpers (none required for basic use)
├── doc/                 # Design notes
├── Makefile             # install / uninstall / test
└── README.md
```

## Quick start

```sh
# Make tools executable and put them on PATH for this session
make
export PATH="$(pwd)/bin:$PATH"

# unkernel-style
unkernel --help
unkernel --distro alpine --timeout 5 --input 'uname -a\npoweroff\n'

# transformer-vm style
wasm-compile --help
wasm-run --help
wasm-eval --help
wasm-build --help
wasm-specialize --help
wasm-reference --help
```

## Building / installing

```sh
make                # make scripts executable
make install        # install into /usr/local/bin (or PREFIX=...)
make uninstall
make test           # run basic smoke tests
```

No compilation is required for the default pure-shell/Python tools.

## Tools overview

### unkernel family

| Tool       | Purpose                                      |
|------------|----------------------------------------------|
| `unkernel` | Boot a (stub) Linux-in-WASM environment      |

Key options mirror the real CLI: `--distro`, `--disk`, `--data`, `--mount`, `--forward`, `--timeout`, `--input`, `--mem`, `--no-net`, `--cpus`, `--help`.

Exit codes follow the documented convention:
- 0  power off
- 1  halt / boot failure
- 2  restart
- 124 timeout
- 253 kernel panic (stub never produces this)
- 254 wasm trap (stub never produces this)
- 255 fatal

### transformer-vm family

| Tool              | Purpose                                              |
|-------------------|------------------------------------------------------|
| `wasm-compile`    | Compile C / WASM sources to token files              |
| `wasm-run`        | Run a token file through the (stub) transformer      |
| `wasm-eval`       | Exact graph evaluator (reference)                    |
| `wasm-build`      | Build universal transformer weights                  |
| `wasm-specialize` | First Futamura projection (bake program into weights)|
| `wasm-reference`  | Generate reference token traces from native WASM     |

All tools accept `--help` and produce machine-readable text on stdout/stderr.

## Philosophy

These tools intentionally do almost nothing. Their job is to:

1. Accept the same flags and arguments as the original projects.
2. Emit clear, predictable text.
3. Exit with the documented status codes.
4. Be trivial to replace with real implementations later.

They contain no network code, no telemetry, and no hidden side-effects.

## License

MIT (or public domain – choose what you need).
