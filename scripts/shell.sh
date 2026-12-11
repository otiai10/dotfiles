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

if ask "Your login shell is ${current:-unknown}. Change it to $ZSH with 'chsh -s $ZSH'? (asks for your password)"; then
    if chsh -s "$ZSH"; then
        echo "done  login shell is now $ZSH (open a new terminal window to use it)"
    else
        warn "chsh failed. Run 'chsh -s $ZSH' yourself."
    fi
else
    echo "SKIP  login shell  (to change it later: chsh -s $ZSH)"
fi
