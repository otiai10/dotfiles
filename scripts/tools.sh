#!/bin/sh
# Install mise and the tools in config/mise/config.toml, plus Claude Code
# and Codex as Homebrew casks.
set -eu
DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
. "$DOTFILES/scripts/lib.sh"

if ! command -v brew >/dev/null 2>&1; then
    warn "$(t "Homebrew is required. Install it from https://brew.sh, then run 'make tools'." \
              "Homebrew が必要です。https://brew.sh からインストールしてから 'make tools' を実行してください。")"
    exit 1
fi

if ! command -v mise >/dev/null 2>&1; then
    if ask "$(t "mise is not installed. Install it now with 'brew install mise'?" \
                "mise が入っていません。いま 'brew install mise' で入れますか？")"; then
        brew install mise
    else
        warn "$(t "Skipped. Run 'brew install mise && make tools' when ready." \
                  "スキップしました。準備ができたら 'brew install mise && make tools' を実行してください。")"
        exit 1
    fi
fi

mise install

# AI coding agents: Homebrew casks (checksummed; update with `brew upgrade`).
cask() {
    name=$1 cask=$2 cmd=$3
    if brew list --cask "$cask" >/dev/null 2>&1; then
        echo "ok    $name"
    elif where=$(command -v "$cmd" 2>/dev/null); then
        warn "$(t "$name is installed outside Homebrew ($where); leaving it as is." \
                  "$name は Homebrew 以外で入っています（${where}）。そのままにします。")"
    elif ask "$(t "$name is not installed. Install it now with 'brew install --cask $cask'?" \
                  "$name が入っていません。いま 'brew install --cask $cask' で入れますか？")"; then
        brew install --cask "$cask"
    else
        echo "SKIP  $name  ($(t "to install later: brew install --cask $cask" "後で入れるには: brew install --cask $cask"))"
    fi
}
cask "Claude Code" claude-code claude
cask "Codex" codex codex
