#!/bin/sh
# Install mise (via Homebrew) and the tools listed in config/mise/config.toml.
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
