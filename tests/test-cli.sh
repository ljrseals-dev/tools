#!/usr/bin/env sh
# End-to-end tests against the pinned Embedded Suite VMB1 backend.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
BACKEND=${EMBEDDED_SUITE_DIR:-$ROOT/vendor/embedded-suite}
export EMBEDDED_SUITE_DIR=$BACKEND
TMP=$(mktemp -d "${TMPDIR:-/tmp}/unix-cli-tools.XXXXXX")
trap 'rm -rf "$TMP"' 0 HUP INT TERM
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
ok() { printf 'ok: %s\n' "$*"; }
success() { "$@" >/dev/null 2>&1 || fail "expected success: $*"; }
failure() { if "$@" >/dev/null 2>&1; then fail "expected failure: $*"; fi; }
for tool in unkernel wasm-compile wasm-run wasm-eval wasm-build wasm-specialize wasm-reference; do
  success "$ROOT/bin/$tool" --help
  success "$ROOT/bin/$tool" --version
done
ok "help and version for all seven commands"
printf 'PUSH 5\nPUSH 10\nADD\nPRINT\nHALT\n' > "$TMP/source program.asm"
success "$ROOT/bin/wasm-compile" --output "$TMP/output dir" "$TMP/source program.asm"
IMAGE="$TMP/output dir/source program.bin"
[ -f "$IMAGE" ] || fail "compiler did not create expected VMB1 image"
C_OUT=$("$ROOT/bin/wasm-run" "$IMAGE" 2>&1) || fail "C VM execution failed: $C_OUT"
case "$C_OUT" in *"Output: 15"*"VM Halted."*) ;; *) fail "unexpected C VM trace: $C_OUT";; esac
P_OUT=$("$ROOT/bin/wasm-eval" "$IMAGE" 2>&1) || fail "Python VM execution failed: $P_OUT"
case "$P_OUT" in *"Output: 15"*"VM Halted."*) ;; *) fail "unexpected Python VM trace: $P_OUT";; esac
PY_OUT=$("$ROOT/bin/wasm-run" --python "$IMAGE" 2>&1) || fail "wasm-run --python failed: $PY_OUT"
case "$PY_OUT" in *"Output: 15"*"VM Halted."*) ;; *) fail "unexpected Python-selected trace: $PY_OUT";; esac
R_OUT=$("$ROOT/bin/wasm-reference" "$IMAGE" 2>&1) || fail "differential reference failed: $R_OUT"
case "$R_OUT" in *"MATCH"*) ;; *) fail "C/Python VM mismatch: $R_OUT";; esac
ok "assembler, C VM, Python reference, and differential trace"
success "$ROOT/bin/wasm-compile" --all --output "$TMP/all examples"
[ -f "$TMP/all examples/example.bin" ] || fail "--all did not compile the available example"
failure "$ROOT/bin/wasm-compile" --output "$TMP/invalid all" "$TMP/source program.asm" --all
[ ! -e "$TMP/invalid all/source program.bin" ] || fail "invalid --all combination wrote a partial artifact"
failure "$ROOT/bin/wasm-compile" --output "$TMP/output dir" "$TMP/source program.asm"
failure "$ROOT/bin/wasm-run" "$TMP/missing.bin"
failure "$ROOT/bin/wasm-run" --model model.bin "$IMAGE"
failure "$ROOT/bin/wasm-compile" --args "hello world" "$TMP/source program.asm"
ok "all-mode validation, output collisions, missing images, and unsupported flags"
python3 - "$TMP" <<'PY'
import pathlib, struct, sys, zlib
root = pathlib.Path(sys.argv[1])
def image(name, payload):
    header = struct.pack("<4sHHI", b"VMB1", len(payload), 1, zlib.crc32(payload) & 0xffffffff)
    (root / name).write_bytes(header + payload)
image("truncated-push.bin", bytes([0x01]))
image("underflow.bin", bytes([0x02, 0x00]))
image("invalid-opcode.bin", bytes([0x7f]))
image("missing-halt.bin", bytes([0x01, 0x01]))
image("stack-full.bin", bytes([0x01, 0x01]) * 256 + bytes([0x00]))
image("stack-overflow.bin", bytes([0x01, 0x01]) * 257 + bytes([0x00]))
PY
success "$ROOT/bin/wasm-run" "$TMP/stack-full.bin"
success "$ROOT/bin/wasm-eval" "$TMP/stack-full.bin"
for image in truncated-push.bin underflow.bin invalid-opcode.bin missing-halt.bin stack-overflow.bin; do
  failure "$ROOT/bin/wasm-run" "$TMP/$image"
  failure "$ROOT/bin/wasm-eval" "$TMP/$image"
done
for image in truncated-push.bin underflow.bin invalid-opcode.bin missing-halt.bin stack-full.bin stack-overflow.bin; do
  "$ROOT/bin/wasm-reference" "$TMP/$image" >/dev/null 2>&1 || fail "reference mismatch for $image"
done
ok "truncated instructions, underflow, invalid opcode, missing HALT, and stack boundaries"
failure "$ROOT/bin/unkernel" --distro alpine
failure "$ROOT/bin/wasm-build" --output "$TMP/fake.weights"
failure "$ROOT/bin/wasm-specialize" "$IMAGE"
[ ! -e "$TMP/fake.weights" ] || fail "unavailable builder created a fake artifact"
ok "unimplemented Linux/model capabilities return unavailable without fake outputs"
printf '%s\n' "All CLI integration tests passed."
