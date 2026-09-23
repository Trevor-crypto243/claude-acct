PREFIX ?= $(HOME)/.local
BINDIR := $(PREFIX)/bin
VERSION := 1.0.0

.PHONY: install uninstall check deb clean

install:
	@install -d "$(BINDIR)"
	@install -m 0755 bin/claude-acct "$(BINDIR)/claude-acct"
	@echo "installed $(BINDIR)/claude-acct"

uninstall:
	@rm -f "$(BINDIR)/claude-acct"
	@echo "removed $(BINDIR)/claude-acct"

check:
	@bash -n bin/claude-acct && echo "syntax OK"
	@command -v shellcheck >/dev/null && shellcheck bin/claude-acct || echo "shellcheck not installed, skipped"

deb:
	@rm -rf build/deb
	@mkdir -p build/deb/DEBIAN build/deb/usr/bin
	@sed 's/@VERSION@/$(VERSION)/' packaging/debian/DEBIAN/control > build/deb/DEBIAN/control
	@install -m 0755 bin/claude-acct build/deb/usr/bin/claude-acct
	@dpkg-deb --build --root-owner-group build/deb build/claude-acct_$(VERSION)_all.deb
	@echo "built build/claude-acct_$(VERSION)_all.deb"

clean:
	@rm -rf build
