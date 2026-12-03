# Shared helpers for scripts/*.sh (POSIX sh).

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
