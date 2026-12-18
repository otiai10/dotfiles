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
# cmux Next keeps keyboard shortcuts in a separate file.
for name in cmux-next.json keybindings.json; do
    link "$DOTFILES/config/cmux-next/$name" "$HOME/.config/cmux-next/$name"
done
# regroup sorts workspaces into per-repository groups; the automation rules
# run it whenever a workspace is created or a prompt is submitted.
link "$DOTFILES/config/cmux/regroup" "$HOME/.config/cmux/regroup"
link "$DOTFILES/cmuxterm/automations.json" "$HOME/.cmuxterm/automations.json"
# Ghostty (and cmux, which reads the same file).
link "$DOTFILES/config/ghostty/config" "$HOME/.config/ghostty/config"
# cmux alone reads this one, after the file above: settings that should differ
# from standalone Ghostty go here. The cmux settings UI writes to it as well.
link "$DOTFILES/config/cmux/config.ghostty" "$HOME/Library/Application Support/com.cmuxterm.app/config.ghostty"

# Ghostty on macOS also reads this file after ~/.config/ghostty/config, and
# whatever it sets wins. Move it aside so the dotfiles version is the only one.
retire_ghostty_appsupport() {
    old="$HOME/Library/Application Support/com.mitchellh.ghostty/config"
    if [ ! -e "$old" ] && [ ! -L "$old" ]; then
        echo "ok    $old ($(t "not present" "ありません"))"
    elif [ ! -s "$old" ]; then
        echo "ok    $old ($(t "empty" "空です"))"
    elif ask "$(t "$old overrides the dotfiles Ghostty config. Move it to a backup?" \
                  "$old が dotfiles の Ghostty 設定を上書きしています。バックアップに移しますか？")"; then
        bak="$old.bak"
        if [ -e "$bak" ] || [ -L "$bak" ]; then bak="$old.bak.$(date +%Y%m%d%H%M%S)"; fi
        mv "$old" "$bak" && echo "move  $old ($(t "saved as $bak" "${bak} に保存しました"))"
    else
        echo "SKIP  $old"
        skipped="$skipped
  $old"
    fi
}
retire_ghostty_appsupport

# cmux ignores a symlinked sidebars directory, so link each file instead.
for f in "$DOTFILES"/config/cmux/sidebars/*; do
    [ -e "$f" ] || continue
    link "$f" "$HOME/.config/cmux/sidebars/$(basename "$f")"
done

# Which sidebar cmux shows is kept in its app preferences, not in cmux.json,
# so linking the file is not enough: select it once through the cmux CLI.
select_sidebar() {
    name=$1
    cmux=$(command -v cmux || echo /Applications/cmux.app/Contents/Resources/bin/cmux)
    [ -x "$cmux" ] || return 0  # cmux is not installed
    # Only classic cmux supports "sidebar select".
    if "$cmux" version 2>/dev/null | grep -q 'cmux-next'; then
        return 0
    fi
    current=$(defaults read com.cmuxterm.app cmuxExtensionSidebarProviderId 2>/dev/null || true)
    if [ "$current" = "cmux.sidebar.custom.$name" ]; then
        echo "ok    cmux sidebar $name"
    elif ask "$(t "Switch the cmux sidebar to $name?" "cmux のサイドバーを ${name} に切り替えますか？")"; then
        if "$cmux" sidebar select "$name" >/dev/null 2>&1; then
            echo "set   cmux sidebar $name"
        else
            echo "SKIP  cmux sidebar $name"
            warn "$(t "Could not switch the sidebar (is cmux running?). Run later: cmux sidebar select $name" \
                      "サイドバーを切り替えられませんでした（cmux は起動していますか？）。あとで実行してください: cmux sidebar select $name")"
        fi
    else
        echo "SKIP  cmux sidebar $name"
    fi
}
select_sidebar workspaces-big

if [ -n "$skipped" ]; then
    warn "$(t "
These were left as is, so the dotfiles version is NOT in effect:$skipped
Run 'make link' again and answer y, or merge them by hand." "
次のファイルはそのまま残したため、dotfiles の設定は反映されていません:$skipped
もう一度 'make link' を実行して y と答えるか、手で内容をまとめてください。")"
fi
