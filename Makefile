# Checks this tap on this Mac, with the commands its CI runs. Homebrew only reads formulae from a
# tap, so make tap first links this checkout in as darkn3rd/vm-tools, as CI's setup step does;
# make untap removes the link.
TAP := darkn3rd/vm-tools
TAP_DIR := $(shell brew --repository)/Library/Taps/darkn3rd/homebrew-vm-tools
FORMULA ?=

.PHONY: doctor deps lint tap untap style build uninstall outdated upstream same-versions tapped formula

# What this Mac is missing for the targets below, and the commands that fix it
doctor:
	@scripts/doctor

# The tools in mise.toml
deps:
	mise install

# Checks the workflows for mistakes (actionlint) and for security problems (zizmor)
lint:
	mise exec -- actionlint
	mise exec -- zizmor .

tap:
	@if [ "$$(readlink "$(TAP_DIR)")" = "$(CURDIR)" ]; then \
		echo "$(TAP) is already this checkout"; \
	elif [ -e "$(TAP_DIR)" ] || [ -L "$(TAP_DIR)" ]; then \
		echo "$(TAP_DIR) is already there: brew untap $(TAP) first" >&2; exit 1; \
	else \
		mkdir -p "$(dir $(TAP_DIR))" && ln -s "$(CURDIR)" "$(TAP_DIR)" && \
		echo "$(TAP) is now this checkout"; \
	fi

# Removes only the link that make tap made
untap: tapped
	rm "$(TAP_DIR)"

# What test-bot's tap-syntax step runs. brew style checks the workflows with shellcheck and
# actionlint, and installs Homebrew's own unless the same versions are on the PATH; there are no
# shellcheck bottles for Intel, so that means building GHC's toolchain. mise puts its copies on the
# PATH, and same-versions stops first if mise.toml no longer matches Homebrew.
style: tapped same-versions
	mise exec -- brew style $(TAP)
	brew readall --aliases --os=all --arch=all $(TAP)
	brew audit --except=installed --tap=$(TAP)

# Builds FORMULA from source, then tests and audits it, as test-bot does for each changed formula
build: tapped formula
	brew install --build-from-source --formula --verbose $(TAP)/$(FORMULA)
	brew test --verbose $(TAP)/$(FORMULA)
	brew linkage --test $(TAP)/$(FORMULA)
	brew audit --strict --online --formula $(TAP)/$(FORMULA)

# Which formulae are behind their fork's newest release tag, as the bump workflow checks each day;
# changes nothing. scripts/bump with no option updates the formulae in this checkout instead.
outdated:
	scripts/bump --check

# Which forks are behind the projects they were forked from; changes nothing
upstream:
	scripts/upstream

# Removes only FORMULA: brew uninstall would also remove every installed dependency that
# nothing needs any more, the formula's or not
uninstall: tapped formula
	HOMEBREW_NO_AUTOREMOVE=1 brew uninstall --formula $(TAP)/$(FORMULA)

same-versions:
	@for tool in shellcheck actionlint; do \
		brew_version=$$(brew info --formula $$tool | sed -n '1s/.* stable \([0-9.]*\).*/\1/p'); \
		mise_version=$$(mise current $$tool); \
		[ "$$brew_version" = "$$mise_version" ] || \
			{ echo "Homebrew's $$tool is $$brew_version and mise.toml's is $$mise_version: set $$tool = \"$$brew_version\" in mise.toml" >&2; exit 1; }; \
	done

tapped:
	@[ "$$(readlink "$(TAP_DIR)")" = "$(CURDIR)" ] || \
		{ echo "$(TAP) isn't this checkout: run make tap first" >&2; exit 1; }

formula:
	@[ -n "$(FORMULA)" ] || { echo "Name a formula: make $(MAKECMDGOALS) FORMULA=hyperkit" >&2; exit 1; }
