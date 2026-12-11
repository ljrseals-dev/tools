# unix-cli-tools Makefile
# Classic Unix style: simple, no magic.

PREFIX  ?= /usr/local
BINDIR  ?= $(PREFIX)/bin
MANDIR  ?= $(PREFIX)/share/man/man1

TOOLS = unkernel wasm-compile wasm-run wasm-eval wasm-build wasm-specialize wasm-reference

.PHONY: all install uninstall test clean

all:
	@chmod +x bin/* 2>/dev/null || true
	@echo "Tools are ready. Add bin/ to PATH or run 'make install'."
	@echo "Note: on some filesystems use 'sh bin/TOOL' instead of './bin/TOOL'."

install: all
	install -d $(DESTDIR)$(BINDIR)
	for t in $(TOOLS); do \
		install -m 755 bin/$$t $(DESTDIR)$(BINDIR)/$$t; \
	done
	@echo "Installed to $(DESTDIR)$(BINDIR)"

uninstall:
	for t in $(TOOLS); do \
		rm -f $(DESTDIR)$(BINDIR)/$$t; \
	done
	@echo "Uninstalled"

test:
	@echo "== smoke tests =="
	@sh bin/unkernel --help >/dev/null
	@sh bin/wasm-compile --help >/dev/null
	@sh bin/wasm-run --help >/dev/null
	@sh bin/wasm-eval --help >/dev/null
	@sh bin/wasm-build --help >/dev/null
	@sh bin/wasm-specialize --help >/dev/null
	@sh bin/wasm-reference --help >/dev/null
	@echo "ok: help works"
	@sh bin/unkernel --timeout 1 --input 'poweroff\n' >/dev/null
	@echo "ok: unkernel stub exit"
	@echo "All smoke tests passed."

clean:
	@echo "Nothing to clean (pure scripts)."
