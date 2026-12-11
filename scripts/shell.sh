#!/bin/sh
# Make zsh the login shell, so ~/.zshrc and ~/.zshenv from this repo are used.
set -eu
DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
. "$DOTFILES/scripts/lib.sh"

ZSH=/bin/zsh

# $SHELL is inherited from the parent process and may be stale; ask the
# directory service for the shell that is actually recorded for this user.
current=$(dscl . -read "/Users/$(id -un)" UserShell 2>/dev/null | awk '{print $2}')
[ -n "$current" ] || current=${SHELL:-}

case "$current" in
    */zsh)
        echo "ok    login shell ($current)"
        exit 0
        ;;
esac

if ask "$(t "Your login shell is ${current:-unknown}. Change it to $ZSH with 'chsh -s $ZSH'? (asks for your password)" \
            "ログインシェルが ${current:-unknown} です。'chsh -s $ZSH' で $ZSH に変更しますか？（パスワードを聞かれます）")"; then
    if chsh -s "$ZSH"; then
        echo "done  $(t "login shell is now $ZSH (open a new terminal window to use it)" \
                        "ログインシェルを $ZSH に変更しました（新しいターミナルウィンドウを開くと反映されます）")"
    else
        warn "$(t "chsh failed. Run 'chsh -s $ZSH' yourself." \
                  "chsh に失敗しました。'chsh -s $ZSH' を手で実行してください。")"
    fi
else
    echo "SKIP  login shell  ($(t "to change it later: chsh -s $ZSH" "後で変更するには: chsh -s $ZSH"))"
fi
