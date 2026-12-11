#!/usr/bin/env sh
# Shared path resolution for the VMB1 command adapters.
set -eu
TOOLS_ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
if [ -n "${EMBEDDED_SUITE_DIR:-}" ]; then
  VM_BACKEND=$EMBEDDED_SUITE_DIR
elif [ -f "$TOOLS_ROOT/vendor/embedded-suite/Makefile" ]; then
  VM_BACKEND=$TOOLS_ROOT/vendor/embedded-suite
elif [ -f "$SCRIPT_DIR/../lib/unix-cli-tools/embedded-suite/host/compiler.py" ]; then
  VM_BACKEND=$SCRIPT_DIR/../lib/unix-cli-tools/embedded-suite
else
  printf '%s\n' "VMB1 backend unavailable. Initialize vendor/embedded-suite or set EMBEDDED_SUITE_DIR." >&2
  exit 69
fi
