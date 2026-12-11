# unix-cli-tools: VMB1 adapters plus an explicitly separate BRICKS-64 backend
PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
LIBDIR ?= $(PREFIX)/lib
MANDIR ?= $(PREFIX)/share/man/man1
DESTDIR ?=
BACKEND_DIR ?= vendor/embedded-suite
BRICKS64_DIR ?= vendor/bricks64-microvm
BRICKS64_BUILD ?= build/bricks64

TOOLS = unkernel microvm-run wasm-compile wasm-run wasm-eval wasm-build wasm-specialize wasm-reference
SCRIPTS = $(addprefix bin/,$(TOOLS))
MANPAGES = $(addprefix man/,$(addsuffix .1,$(TOOLS)))

.PHONY: all check lint backend bricks64-build bricks64-test test install uninstall clean

all: check backend
	@printf '%s\n' "CLI and VMB1 host backend are ready. BRICKS-64 is built separately with 'make bricks64-build'."

check:
	@set -eu; for script in $(SCRIPTS) tests/test-cli.sh tests/test-microvm-cli.sh; do sh -n "$$script"; done
	@python3 -c 'import ast, pathlib; ast.parse(pathlib.Path("lib/vm_reference.py").read_text(encoding="utf-8"))'
	@printf '%s\n' "ok: POSIX shell and Python syntax"

lint: check

backend:
	@test -f "$(BACKEND_DIR)/Makefile" || { echo "missing pinned Embedded Suite submodule: run git submodule update --init --recursive" >&2; exit 69; }
	$(MAKE) -C "$(BACKEND_DIR)" firmware_sim

bricks64-build:
	@test -f "$(BRICKS64_DIR)/CMakeLists.txt" || { echo "missing BRICKS-64 source at $(BRICKS64_DIR); see docs/BRICKS64-INTEGRATION.md" >&2; exit 69; }
	cmake -S "$(BRICKS64_DIR)" -B "$(BRICKS64_BUILD)" -DB64_BUILD_GUEST=OFF
	cmake --build "$(BRICKS64_BUILD)" --target brick64-vmm --parallel

bricks64-test: bricks64-build
	ctest --test-dir "$(BRICKS64_BUILD)" --output-on-failure -R "^(protocol|sys_boundary|config|seccomp_kills_disallowed|kernel_config_audit)$$"

test: check backend
	$(MAKE) -C "$(BACKEND_DIR)" test
	@EMBEDDED_SUITE_DIR="$(BACKEND_DIR)" sh tests/test-cli.sh
	@sh tests/test-microvm-cli.sh
	@printf '%s\n' "BRICKS-64 build/KVM tests are separate; run make bricks64-test on a Linux host."

install: check backend
	install -d "$(DESTDIR)$(BINDIR)" "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/host" "$(DESTDIR)$(LIBDIR)/unix-cli-tools" "$(DESTDIR)$(MANDIR)"
	@set -eu; for tool in $(TOOLS); do install -m 755 "bin/$$tool" "$(DESTDIR)$(BINDIR)/$$tool"; done
	install -m 755 "$(BACKEND_DIR)/firmware_sim" "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/firmware_sim"
	install -m 644 "$(BACKEND_DIR)/host/compiler.py" "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/host/compiler.py"
	install -m 644 "$(BACKEND_DIR)/LICENSE" "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/LICENSE"
	install -m 644 "lib/vm_reference.py" "$(DESTDIR)$(LIBDIR)/unix-cli-tools/vm_reference.py"
	@set -eu; for page in $(MANPAGES); do install -m 644 "$$page" "$(DESTDIR)$(MANDIR)/$$(basename "$$page")"; done
	@printf 'Installed CLI, VMB1 backend, and man pages. BRICKS-64 supervisor is built separately.\n'

uninstall:
	@set -eu; for tool in $(TOOLS); do rm -f "$(DESTDIR)$(BINDIR)/$$tool"; done
	@set -eu; for page in $(MANPAGES); do rm -f "$(DESTDIR)$(MANDIR)/$$(basename "$$page")"; done
	rm -f "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/firmware_sim"
	rm -f "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/host/compiler.py"
	rm -f "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/LICENSE"
	rm -f "$(DESTDIR)$(LIBDIR)/unix-cli-tools/vm_reference.py"
	@rmdir "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/host" "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite" "$(DESTDIR)$(LIBDIR)/unix-cli-tools" 2>/dev/null || true
	@printf '%s\n' "Removed known unix-cli-tools files; unrelated files and directories were retained."

clean:
	$(MAKE) -C "$(BACKEND_DIR)" clean
	@rm -rf lib/__pycache__ tests/*.tmp "$(BRICKS64_BUILD)"
