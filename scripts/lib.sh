# Shared helpers for scripts/*.sh (POSIX sh).

# Message language, from the environment at run time:
# DOTFILES_LANG > LC_ALL > LC_MESSAGES > LANG; ja* -> Japanese, anything else
# (unset, empty, C, en_US, ...) -> English. Japanese text is printed as UTF-8.
_lang=${DOTFILES_LANG:-${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}}
case "$_lang" in ja*) _lang=ja ;; *) _lang=en ;; esac

# t EN JA: print the message for the current language. Status labels
# (ok/link/fix/SKIP/done) and the item names after them stay untranslated.
# Both messages are expanded, so in the Japanese one write ${var} (not $var)
# right before a non-ASCII character: /bin/sh may read it as part of the name.
t() { if [ "$_lang" = ja ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

# ask QUESTION: prompt y/N on the terminal; returns 0 for yes.
# YES=1 answers yes to everything; with no terminal the answer is no.
ask() {
    [ "${YES:-}" = 1 ] && return 0
    { : </dev/tty; } 2>/dev/null || return 1
    printf '%s [y/N] ' "$1" >/dev/tty
    read -r _ans </dev/tty || return 1
    case "$_ans" in [yY]*) return 0 ;; *) return 1 ;; esac
}

warn() { printf '\033[33m%s\033[0m\n' "$*" >&2; }
