DOTFILES := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))

.PHONY: install link config tools

## Set up everything (safe to re-run; asks before replacing anything)
install: link config tools

## Symlink config files into $HOME (see scripts/link.sh)
link:
	@"$(DOTFILES)/scripts/link.sh"

## Apply global settings
config:
	git config --global core.excludesFile "$(DOTFILES)/git/gitignore_global"

## Install mise (via Homebrew) and the tools in config/mise/config.toml
tools:
	@"$(DOTFILES)/scripts/tools.sh"
