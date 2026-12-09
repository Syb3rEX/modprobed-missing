PREFIX ?= /usr
DESTDIR ?=

install:
	install -Dm755 modprobed-missing $(DESTDIR)$(PREFIX)/bin/modprobed-missing
	install -Dm644 systemd/modprobed-missing.service $(DESTDIR)$(PREFIX)/lib/systemd/user/modprobed-missing.service
	install -Dm644 systemd/modprobed-missing.timer $(DESTDIR)$(PREFIX)/lib/systemd/user/modprobed-missing.timer
	install -Dm644 README.md $(DESTDIR)$(PREFIX)/share/doc/modprobed-missing/README.md
	install -Dm644 LICENSE $(DESTDIR)$(PREFIX)/share/licenses/modprobed-missing/LICENSE

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/modprobed-missing \
	      $(DESTDIR)$(PREFIX)/lib/systemd/user/modprobed-missing.service \
	      $(DESTDIR)$(PREFIX)/lib/systemd/user/modprobed-missing.timer
	rm -rf $(DESTDIR)$(PREFIX)/share/doc/modprobed-missing $(DESTDIR)$(PREFIX)/share/licenses/modprobed-missing

check:
	bash -n modprobed-missing

.PHONY: install uninstall check
