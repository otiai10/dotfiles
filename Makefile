DOTFILES := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))

# link SRC DST: create a symlink unless DST already exists.
# Never overwrites an existing file; reports what it did.
LINK = link() { \
	if [ -L "$$2" ] && [ "$$(readlink "$$2")" = "$$1" ]; then echo "ok    $$2"; \
	elif [ -e "$$2" ] || [ -L "$$2" ]; then echo "SKIP  $$2 (already exists, not linked to dotfiles)"; \
	else mkdir -p "$$(dirname "$$2")" && ln -s "$$1" "$$2" && echo "link  $$2"; fi; \
}; link

.PHONY: install link config tools

## Set up everything (safe to re-run)
install: link config tools

## Symlink config files into $HOME
link:
	@$(LINK) "$(DOTFILES)/.zshrc" "$(HOME)/.zshrc"
	@$(LINK) "$(DOTFILES)/.mise/config.toml" "$(HOME)/.config/mise/config.toml"
	@$(LINK) "$(DOTFILES)/.vscode/settings.json" "$(HOME)/Library/Application Support/Code/User/settings.json"
	@# cmux ignores a symlinked sidebars directory, so link each file instead.
	@for f in "$(DOTFILES)"/.cmux/sidebars/*; do \
		[ -e "$$f" ] || continue; \
		$(LINK) "$$f" "$(HOME)/.config/cmux/sidebars/$$(basename "$$f")"; \
	done

## Apply global settings (git, macOS defaults)
config:
	git config --global core.excludesFile "$(DOTFILES)/.gitignore_global"
	@# Allow key repeat for the Vim extension in VS Code variants
	defaults write com.microsoft.VSCode ApplePressAndHoldEnabled -bool false
	defaults write com.microsoft.VSCodeInsiders ApplePressAndHoldEnabled -bool false
	defaults write com.vscodium ApplePressAndHoldEnabled -bool false

## Install mise and the tools pinned in .mise/config.toml
tools:
	@command -v mise >/dev/null || brew install mise
	mise install
