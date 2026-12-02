# Real location of this repo (resolves the ~/.zshrc symlink)
export DOTFILES=${${(%):-%x}:A:h}

# lang
export LANG=ja_JP.UTF-8

# beep sound
setopt no_beep

# History
export HISTFILE=${DOTFILES}/.zsh/history

# complement
setopt magic_equal_subst
autoload -Uz compinit
compinit -d ${DOTFILES}/.zsh/zcompdump

# Vim
export VIMINIT="source ${DOTFILES}/.vimrc"

# Others
source ${DOTFILES}/.zsh/paths
source ${DOTFILES}/.zsh/prompts
source ${DOTFILES}/.zsh/aliases
