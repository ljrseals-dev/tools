#!/usr/bin/env sh
# Contract tests for the public CLI surface. These test stubs, not real engines.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d "${TMPDIR:-/tmp}/unix-cli-tools.XXXXXX")
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
expect_success() { "$@" >/dev/null 2>&1 || fail "expected success: $*"; }
expect_failure() { if "$@" >/dev/null 2>&1; then fail "expected failure: $*"; fi; }
for tool in unkernel wasm-compile wasm-run wasm-eval wasm-build wasm-specialize wasm-reference; do
  expect_success sh "$ROOT/bin/$tool" --help
  expect_success sh "$ROOT/bin/$tool" --version
done
printf '%s\n' "ok: help and version for all seven commands"
expect_failure sh "$ROOT/bin/wasm-run" --unknown
expect_failure sh "$ROOT/bin/wasm-eval" --unknown
expect_failure sh "$ROOT/bin/wasm-run" "$TMP/does-not-exist"
expect_failure sh "$ROOT/bin/wasm-eval" "$TMP/does-not-exist"
printf '%s\n' "ok: unknown options and missing VM inputs fail"
printf 'PROGRAM sample\nTOKENS 0x00\n' > "$TMP/input file.txt"
expect_success sh "$ROOT/bin/wasm-run" "$TMP/input file.txt"
expect_success sh "$ROOT/bin/wasm-eval" -- "$TMP/input file.txt"
printf '%s\n' "ok: paths containing spaces remain one argument"
printf 'keep-me\n' > "$TMP/existing.bin"
expect_failure sh "$ROOT/bin/wasm-build" --output "$TMP/existing.bin"
[ "$(cat "$TMP/existing.bin")" = "keep-me" ] || fail "wasm-build overwrote existing output"
expect_failure sh "$ROOT/bin/wasm-specialize" "$TMP/does-not-exist"
printf '%s\n' "ok: output collision and missing specialization source are rejected"
printf '%s\n' "All CLI contract tests passed."
