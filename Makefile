#
# Poshli Makefile
#
# SPDX-License-Identifier: LGPL-3.0-only
# Copyright (C) Taodar
# This file is part of Poshli. See LICENSE for the full license text.
#

PREFIX ?= $(HOME)/.local
DESTDIR ?=
POSHLI_TEST_SHELL ?= /bin/sh
BUNDLE_OUTPUT ?= poshli.sh
BUNDLE_SOURCES = src/core.sh src/num.sh src/fs.sh src/system.sh src/case_data.sh src/str.sh src/encoding.sh src/time.sh
LIBDIR = $(DESTDIR)$(PREFIX)/lib/poshli

.PHONY: all bundle check-bundle check-bashisms check-hygiene api-inventory case-data check-examples test test-bundle install uninstall clean

all: bundle

bundle: $(BUNDLE_OUTPUT)

$(BUNDLE_OUTPUT): $(BUNDLE_SOURCES) Makefile
	@printf 'Generating %s bundle...\n' "$@"
	@rm -f "$@.tmp"
	@printf '#!/bin/sh\n#\n# Poshli\n#\n# SPDX-License-Identifier: LGPL-3.0-only AND Unicode-DFS-2016\n# Copyright (C) Taodar\n# This file is part of Poshli. See LICENSE for the full license text.\n#\n# This bundle contains Unicode case mapping data derived from the Unicode\n# Character Database, Unicode 15.0.0. Unicode data copyright (C) 1991-2022\n# Unicode, Inc.; licensed under the Unicode License Agreement - Data Files and\n# Software (2016) (SPDX: Unicode-DFS-2016).\n# See LICENSES/Unicode-DFS-2016.txt for the full license text.\n# <https://spdx.org/licenses/Unicode-DFS-2016.html>.\n#\n' > "$@.tmp"
	@printf '[ -n "$${_POSHLI_LOADED+x}" ] && return 0\ncase $$- in\n\t*a*) set +a; _poshli_allexport=1 ;;\n\t*) unset _poshli_allexport ;;\nesac\n_POSHLI_LOADED=1\n' >> "$@.tmp"
	@awk '/^[[:space:]]*#/ { next } { print }' $(BUNDLE_SOURCES) >> "$@.tmp"
	@printf 'if [ -n "$${_poshli_allexport+x}" ]; then\n\tunset _poshli_allexport\n\tset -a\nfi\n' >> "$@.tmp"
	@chmod 644 "$@.tmp"
	@mv -f "$@.tmp" "$@"
	@printf '%s generated successfully.\n' "$@"

check-bundle:
	@tmp="poshli.sh.check.$$$$"; \
	trap 'rm -f "$$tmp"' 0 1 2 3 6 15; \
	rm -f "$$tmp"; \
	$(MAKE) --no-print-directory bundle BUNDLE_OUTPUT="$$tmp" >/dev/null || exit 1; \
	if cmp -s "$$tmp" poshli.sh; then \
		printf 'poshli.sh is synchronized with src/.\n'; \
	else \
		printf 'ERROR: poshli.sh is out of date with src/. Run "make bundle".\n' >&2; \
		exit 1; \
	fi

check-bashisms:
	@sh tools/ci/check_bashisms.sh

check-hygiene:
	@sh tools/ci/check_source_hygiene.sh

api-inventory:
	@sh tools/ci/api_inventory.sh

case-data:
	@printf 'Generating src/case_data.sh...\n'
	@python3 tools/gen_case.py > src/case_data.sh.tmp || { rm -f src/case_data.sh.tmp; exit 1; }
	@mv -f src/case_data.sh.tmp src/case_data.sh
	@printf 'src/case_data.sh generated successfully.\n'

check-examples:
	@for f in examples/*.sh; do \
		printf 'Running %s...\n' "$$f"; \
		sh "$$f" >/dev/null || exit 1; \
	done

test: bundle
	@POSHLI_TEST_SHELL="$(POSHLI_TEST_SHELL)" $(POSHLI_TEST_SHELL) ./tests/run_all.sh

test-bundle: bundle
	@POSHLI_TEST_BUNDLE=1 POSHLI_TEST_SHELL="$(POSHLI_TEST_SHELL)" $(POSHLI_TEST_SHELL) ./tests/run_all.sh

install: bundle
	@printf 'Installing poshli.sh to %s...\n' "$(LIBDIR)"
	@mkdir -p "$(LIBDIR)/LICENSES"
	@cp poshli.sh LICENSE NOTICE "$(LIBDIR)/"
	@cp LICENSES/Unicode-DFS-2016.txt LICENSES/GPL-3.0-only.txt "$(LIBDIR)/LICENSES/"
	@chmod 644 "$(LIBDIR)/poshli.sh" "$(LIBDIR)/LICENSE" "$(LIBDIR)/NOTICE" "$(LIBDIR)/LICENSES/Unicode-DFS-2016.txt" "$(LIBDIR)/LICENSES/GPL-3.0-only.txt"
	@printf 'Successfully installed poshli.sh to %s/poshli.sh\n' "$(LIBDIR)"

uninstall:
	@printf 'Removing %s/poshli.sh...\n' "$(LIBDIR)"
	@rm -f "$(LIBDIR)/poshli.sh" "$(LIBDIR)/LICENSE" "$(LIBDIR)/NOTICE" "$(LIBDIR)/LICENSES/Unicode-DFS-2016.txt" "$(LIBDIR)/LICENSES/GPL-3.0-only.txt"
	@rmdir "$(LIBDIR)/LICENSES" 2>/dev/null || true
	@rmdir "$(LIBDIR)" 2>/dev/null || true
	@printf 'Successfully uninstalled Poshli.\n'

clean:
	@rm -f poshli.sh.tmp poshli.sh.check.*
