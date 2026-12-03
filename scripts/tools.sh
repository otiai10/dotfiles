#!/bin/sh
# Install mise and the tools in config/mise/config.toml, plus Claude Code
# and Codex as Homebrew casks.
set -eu
DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
. "$DOTFILES/scripts/lib.sh"

if ! command -v brew >/dev/null 2>&1; then
    warn "Homebrew is required. Install it from https://brew.sh, then run 'make tools'."
    exit 1
fi

if ! command -v mise >/dev/null 2>&1; then
    if ask "mise is not installed. Install it now with 'brew install mise'?"; then
        brew install mise
    else
        warn "Skipped. Run 'brew install mise && make tools' when ready."
        exit 1
    fi
fi

mise install

# AI coding agents: Homebrew casks (checksummed; update with `brew upgrade`).
cask() {
    name=$1 cask=$2 cmd=$3
    if brew list --cask "$cask" >/dev/null 2>&1; then
        echo "ok    $name"
    elif command -v "$cmd" >/dev/null 2>&1; then
        warn "$name is installed outside Homebrew ($(command -v "$cmd")); leaving it as is."
    elif ask "$name is not installed. Install it now with 'brew install --cask $cask'?"; then
        brew install --cask "$cask"
    else
        echo "SKIP  $name  (to install later: brew install --cask $cask)"
    fi
}
cask "Claude Code" claude-code claude
cask "Codex" codex codex
