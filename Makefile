# unix-cli-tools: VMB1 VM command adapters
PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
LIBDIR ?= $(PREFIX)/lib
MANDIR ?= $(PREFIX)/share/man/man1
DESTDIR ?=
BACKEND_DIR ?= vendor/embedded-suite

TOOLS = unkernel wasm-compile wasm-run wasm-eval wasm-build wasm-specialize wasm-reference
SCRIPTS = $(addprefix bin/,$(TOOLS))
MANPAGES = man/unkernel.1 man/wasm-run.1 man/wasm-compile.1 man/wasm-eval.1 man/wasm-reference.1 man/wasm-build.1 man/wasm-specialize.1

.PHONY: all check lint backend test install uninstall clean

all: check backend
	@printf '%s\n' "CLI and VMB1 host backend are ready."

check:
	@set -eu; for script in $(SCRIPTS) tests/test-cli.sh; do sh -n "$$script"; done
	@python3 -c 'import ast, pathlib; ast.parse(pathlib.Path("lib/vm_reference.py").read_text(encoding="utf-8"))'
	@printf '%s\n' "ok: POSIX shell and Python syntax"

lint: check

backend:
	@test -f "$(BACKEND_DIR)/Makefile" || { echo "missing pinned backend submodule: run git submodule update --init --recursive" >&2; exit 69; }
	$(MAKE) -C "$(BACKEND_DIR)" firmware_sim

test: check backend
	$(MAKE) -C "$(BACKEND_DIR)" test
	@EMBEDDED_SUITE_DIR="$(BACKEND_DIR)" sh tests/test-cli.sh

install: check backend
	install -d "$(DESTDIR)$(BINDIR)" "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/host" "$(DESTDIR)$(LIBDIR)/unix-cli-tools" "$(DESTDIR)$(MANDIR)"
	@set -eu; for tool in $(TOOLS); do install -m 755 "bin/$$tool" "$(DESTDIR)$(BINDIR)/$$tool"; done
	install -m 755 "$(BACKEND_DIR)/firmware_sim" "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/firmware_sim"
	install -m 644 "$(BACKEND_DIR)/host/compiler.py" "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/host/compiler.py"
	install -m 644 "$(BACKEND_DIR)/LICENSE" "$(DESTDIR)$(LIBDIR)/unix-cli-tools/embedded-suite/LICENSE"
	install -m 644 "lib/vm_reference.py" "$(DESTDIR)$(LIBDIR)/unix-cli-tools/vm_reference.py"
	@set -eu; for page in $(MANPAGES); do install -m 644 "$$page" "$(DESTDIR)$(MANDIR)/$$(basename "$$page")"; done
	@printf 'Installed CLI, VMB1 backend, and man pages.\n'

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
	@rm -rf lib/__pycache__ tests/*.tmp
