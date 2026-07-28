DEST ?= /var/lib/didiwiki
URL  ?= http://127.0.0.1:8000

.PHONY: help install check lint fmt uninstall test
.DEFAULT_GOAL := help

help:  ## show this help
	@grep -hE '^[a-z-]+:.*##' $(MAKEFILE_LIST) \
	  | sed -E 's/:.*## /\t/' | expand -t14 | sed 's/^/  make /'

install:  ## deploy the theme. NOTE: execute "systemctl restart didiwiki-refresh-home" or "refresh-home.sh" to reflect changes
	sudo install -o didiwiki -g didiwiki -m 644 src/configuration/* $(DEST)/configuration/
	sudo install -o didiwiki -g didiwiki -m 644 src/html/*          $(DEST)/html/
	sudo install -m 755 refresh-home.sh /usr/bin/didiwiki-refresh-home

check:  ## confirm the daemon is serving the staged stylesheet
	@curl -s $(URL)/styles.css | cmp -s - src/configuration/styles.css \
	  && echo "OK: server is serving the staged stylesheet." \
	  || { echo "FAIL: served styles.css differs - was 'make install' run?"; exit 1; }

lint:  ## run biome (CSS/JS) and shellcheck; skips whichever is missing
	@command -v biome >/dev/null \
	  && biome check . \
	  || echo "skipping biome (not installed: npm i -g @biomejs/biome)"
	@command -v shellcheck >/dev/null \
	  && shellcheck refresh-home.sh && echo "shellcheck: clean" \
	  || echo "skipping shellcheck (not installed: apt install shellcheck)"

fmt:  ## reformat the JS with biome (CSS and .htm are hand-maintained)
	biome format --write .

test:  ## run the tests/ unit tests (vendored Unity + cmocka, no didiwiki/ involved)
	$(MAKE) --no-print-directory -C tests test

uninstall:  ## remove the theme; didiwiki rewrites its stock defaults on restart
	sudo rm -f $(addprefix $(DEST)/configuration/,$(notdir $(wildcard src/configuration/*)))
	sudo rm -f $(addprefix $(DEST)/html/,$(notdir $(wildcard src/html/*)))
	@$(MAKE) --no-print-directory restart
