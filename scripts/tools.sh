#!/bin/sh
# Install mise and the tools in config/mise/config.toml, plus pnpm,
# Claude Code and Codex via Homebrew.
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

# Tools that don't need per-project versions: Homebrew (checksummed; update
# with `brew upgrade`). Asked only when not installed yet.
brew_pkg() {
    name=$1 kind=$2 pkg=$3 cmd=$4   # kind: --formula | --cask
    if brew list "$kind" "$pkg" >/dev/null 2>&1; then
        echo "ok    $name"
    elif command -v "$cmd" >/dev/null 2>&1; then
        warn "$name is installed outside Homebrew ($(command -v "$cmd")); leaving it as is."
    elif ask "$name is not installed. Install it now with 'brew install $kind $pkg'?"; then
        brew install "$kind" "$pkg"
    else
        echo "SKIP  $name  (to install later: brew install $kind $pkg)"
    fi
}
brew_pkg "pnpm"        --formula pnpm        pnpm
brew_pkg "Claude Code" --cask    claude-code claude
brew_pkg "Codex"       --cask    codex       codex
