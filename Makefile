DOTFILES := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))

# link SRC DST: create a symlink unless DST already exists.
# Never overwrites an existing file; only a dangling symlink (e.g. left
# behind after moving/renaming this repo) is replaced.
LINK = link() { \
	if [ -L "$$2" ] && [ "$$(readlink "$$2")" = "$$1" ]; then echo "ok    $$2"; \
	elif [ -L "$$2" ] && [ ! -e "$$2" ]; then ln -sfn "$$1" "$$2" && echo "fix   $$2"; \
	elif [ -e "$$2" ] || [ -L "$$2" ]; then echo "SKIP  $$2 (already exists, not linked to dotfiles)"; \
	else mkdir -p "$$(dirname "$$2")" && ln -s "$$1" "$$2" && echo "link  $$2"; fi; \
}; link

.PHONY: install link config tools

## Set up everything (safe to re-run)
install: link config tools

## Symlink config files into $HOME
link:
	@$(LINK) "$(DOTFILES)/zsh/zshrc" "$(HOME)/.zshrc"
	@$(LINK) "$(DOTFILES)/config/mise/config.toml" "$(HOME)/.config/mise/config.toml"
	@# cmux ignores a symlinked sidebars directory, so link each file instead.
	@for f in "$(DOTFILES)"/config/cmux/sidebars/*; do \
		[ -e "$$f" ] || continue; \
		$(LINK) "$$f" "$(HOME)/.config/cmux/sidebars/$$(basename "$$f")"; \
	done

## Apply global settings
config:
	git config --global core.excludesFile "$(DOTFILES)/git/gitignore_global"

## Install mise and the tools pinned in config/mise/config.toml
tools:
	@command -v mise >/dev/null || brew install mise
	mise install
