#!/bin/sh
# Point git's global core.excludesFile at git/gitignore_global in this repo.
#   - already set to it              -> ok
#   - set to a moved dotfiles copy   -> re-pointed (e.g. after moving the repo)
#   - set to something else          -> asks, and prints the old value
#   - unset, but ~/.config/git/ignore exists (git reads it only while
#     core.excludesFile is unset)    -> asks
#   - unset                          -> set
set -eu
DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
. "$DOTFILES/scripts/lib.sh"

want="$DOTFILES/git/gitignore_global"
current=$(git config --global --get core.excludesFile 2>/dev/null || true)
xdg_ignore="${XDG_CONFIG_HOME:-$HOME/.config}/git/ignore"

set_it() { git config --global core.excludesFile "$want"; }

skip() {
    echo "SKIP  core.excludesFile"
    warn "$(t "core.excludesFile was left as is, so git/gitignore_global is NOT in effect.
Run 'make config' again and answer y, or add its patterns to your own ignore file." \
              "core.excludesFile はそのまま残したため、git/gitignore_global は反映されていません。
もう一度 'make config' を実行して y と答えるか、その中身を自分の ignore ファイルに足してください。")"
}

# git expands a leading ~/ in this setting; do the same to check the file.
case "$current" in
    "~/"*) current_path="$HOME/${current#"~/"}" ;;
    *) current_path=$current ;;
esac

# A dotfiles checkout that is gone (the repo was moved): re-point without asking.
moved_away() {
    case "$current" in */git/gitignore_global) [ ! -e "$current_path" ] ;; *) return 1 ;; esac
}

if [ "$current" = "$want" ]; then
    echo "ok    core.excludesFile"
elif moved_away; then
    set_it && echo "fix   core.excludesFile ($(t "was $current" "元の値: $current"))"
elif [ -n "$current" ]; then
    if ask "$(t "core.excludesFile is set to $current. Replace it with $want?" \
                "core.excludesFile は ${current} に設定されています。${want} に置き換えますか？")"; then
        set_it
        echo "set   core.excludesFile ($(t "was $current; to restore: git config --global core.excludesFile '$current'" \
                                           "元の値: ${current}。戻すには: git config --global core.excludesFile '$current'"))"
    else
        skip
    fi
elif [ -e "$xdg_ignore" ]; then
    if ask "$(t "git now reads $xdg_ignore as your global ignore file, and stops reading it once core.excludesFile is set. Set it to $want anyway?" \
                "いまは ${xdg_ignore} がグローバルな ignore ファイルとして使われていますが、core.excludesFile を設定すると読まれなくなります。それでも ${want} に設定しますか？")"; then
        set_it
        echo "set   core.excludesFile ($(t "$xdg_ignore is no longer read; copy its patterns into $want if you still need them" \
                                           "${xdg_ignore} は読まれなくなりました。必要なら中身を ${want} に移してください"))"
    else
        skip
    fi
else
    set_it && echo "set   core.excludesFile"
fi
