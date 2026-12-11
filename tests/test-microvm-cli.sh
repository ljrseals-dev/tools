#!/usr/bin/env sh
# CLI contract tests for the BRICKS-64 launcher; fake supervisor only verifies argv forwarding.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d "\${TMPDIR:-/tmp}/microvm-cli.XXXXXX")
trap 'rm -rf "$TMP"' 0 HUP INT TERM
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
ok() { printf 'ok: %s\n' "$*"; }
success() { "$@" >/dev/null 2>&1 || fail "expected success: $*"; }
failure() { if "$@" >/dev/null 2>&1; then fail "expected failure: $*"; fi; }
success sh "$ROOT/bin/microvm-run" --help
success sh "$ROOT/bin/microvm-run" --version
failure sh "$ROOT/bin/microvm-run"
failure sh "$ROOT/bin/microvm-run" --config
failure sh "$ROOT/bin/microvm-run" --unknown
mkdir -p "$TMP/jail root" "$TMP/cgroup"
printf 'kernel=/tmp/vmlinuz\ninitrd=/tmp/initrd.img\n' > "$TMP/vm config.conf"
cat > "$TMP/fake-vmm" <<'EOF'
#!/usr/bin/env sh
printf '%s\n' "$@" > "$ARGV_CAPTURE"
EOF
chmod 755 "$TMP/fake-vmm"
export ARGV_CAPTURE="$TMP/argv"
success sh "$ROOT/bin/microvm-run" --config "$TMP/vm config.conf" --jail-root "$TMP/jail root" --cgroup-dir "$TMP/cgroup" --report "$TMP/report.json" --vmm "$TMP/fake-vmm"
EXPECTED=$(printf '%s\n' "$TMP/vm config.conf" "$TMP/jail root" "$TMP/cgroup" --report "$TMP/report.json")
ACTUAL=$(cat "$TMP/argv")
[ "$ACTUAL" = "$EXPECTED" ] || fail "launcher did not preserve argument boundaries"
failure sh "$ROOT/bin/microvm-run" --config "$TMP/missing" --jail-root "$TMP/jail root" --vmm "$TMP/fake-vmm"
failure sh "$ROOT/bin/microvm-run" --config "$TMP/vm config.conf" --jail-root "$TMP/missing" --vmm "$TMP/fake-vmm"
failure sh "$ROOT/bin/microvm-run" --config "$TMP/vm config.conf" --jail-root "$TMP/jail root" --vmm "$TMP/missing-vmm"
ok "help/version, required arguments, filesystem validation, and safe argv forwarding"
printf '%s\n' "All BRICKS-64 launcher CLI tests passed."
