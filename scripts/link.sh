#!/bin/sh
# Symlink files from this repo into $HOME.
#   - already linked          -> ok
#   - dangling symlink        -> re-pointed (e.g. after moving the repo)
#   - something else is there -> asks whether to back it up and link
set -eu
DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
. "$DOTFILES/scripts/lib.sh"

skipped=""

link() {
    src=$1 dst=$2
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        echo "ok    $dst"
    elif [ -L "$dst" ] && [ ! -e "$dst" ]; then
        ln -sfn "$src" "$dst" && echo "fix   $dst"
    elif [ -e "$dst" ] || [ -L "$dst" ]; then
        if ask "$(t "$dst already exists. Move it to a backup and link to dotfiles?" \
                    "$dst はすでにあります。バックアップに移して dotfiles へのリンクに置き換えますか？")"; then
            bak="$dst.bak"
            if [ -e "$bak" ] || [ -L "$bak" ]; then bak="$dst.bak.$(date +%Y%m%d%H%M%S)"; fi
            mv "$dst" "$bak" && ln -s "$src" "$dst" && echo "link  $dst ($(t "old one saved as $bak" "元のファイルは $bak に保存しました"))"
        else
            echo "SKIP  $dst"
            skipped="$skipped
  $dst"
        fi
    else
        mkdir -p "$(dirname "$dst")" && ln -s "$src" "$dst" && echo "link  $dst"
    fi
}

link "$DOTFILES/zsh/zshrc" "$HOME/.zshrc"
link "$DOTFILES/zsh/zshenv" "$HOME/.zshenv"
link "$DOTFILES/config/mise/config.toml" "$HOME/.config/mise/config.toml"
# cmux writes through this symlink (it resolves the link before its atomic
# replace), so settings changed in the cmux UI show up as a diff in this repo.
link "$DOTFILES/config/cmux/cmux.json" "$HOME/.config/cmux/cmux.json"
# regroup sorts workspaces into per-repository groups; the automation rules
# run it whenever a workspace is created or a prompt is submitted.
link "$DOTFILES/config/cmux/regroup" "$HOME/.config/cmux/regroup"
link "$DOTFILES/cmuxterm/automations.json" "$HOME/.cmuxterm/automations.json"
# cmux ignores a symlinked sidebars directory, so link each file instead.
for f in "$DOTFILES"/config/cmux/sidebars/*; do
    [ -e "$f" ] || continue
    link "$f" "$HOME/.config/cmux/sidebars/$(basename "$f")"
done

if [ -n "$skipped" ]; then
    warn "$(t "
These were left as is, so the dotfiles version is NOT in effect:$skipped
Run 'make link' again and answer y, or merge them by hand." "
次のファイルはそのまま残したため、dotfiles の設定は反映されていません:$skipped
もう一度 'make link' を実行して y と答えるか、手で内容をまとめてください。")"
fi
