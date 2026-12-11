# unix-cli-tools Makefile
# Portable make + POSIX shell. No implicit backend compilation.

PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
MANDIR ?= $(PREFIX)/share/man/man1
DESTDIR ?=

TOOLS = unkernel wasm-compile wasm-run wasm-eval wasm-build wasm-specialize wasm-reference
SCRIPTS = $(addprefix bin/,$(TOOLS))

.PHONY: all check test install uninstall clean

all: check
	@printf '%s\n' "CLI scripts passed POSIX shell syntax checks."

check:
	@set -eu; for script in $(SCRIPTS) tests/test-cli.sh; do \
		sh -n "$$script"; \
	done
	@printf '%s\n' "ok: POSIX shell syntax"

test: check
	@sh tests/test-cli.sh

install: check
	install -d "$(DESTDIR)$(BINDIR)"
	@set -eu; for tool in $(TOOLS); do \
		install -m 755 "bin/$$tool" "$(DESTDIR)$(BINDIR)/$$tool"; \
	done
	@printf 'Installed CLI stubs to %s\n' "$(DESTDIR)$(BINDIR)"

uninstall:
	@set -eu; for tool in $(TOOLS); do \
		if [ -f "$(DESTDIR)$(BINDIR)/$$tool" ]; then \
			rm -f "$(DESTDIR)$(BINDIR)/$$tool"; \
		fi; \
	done
	@printf 'Removed known CLI names from %s (directory retained).\n' "$(DESTDIR)$(BINDIR)"

clean:
	@printf '%s\n' "Nothing to clean."
