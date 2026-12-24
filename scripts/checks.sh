# shellcheck shell=bash
# Assertions the check-*.sh scripts source. End the script with `exit "$fail"`.

# shellcheck disable=SC2034 # read by the sourcing script
fail=0

require_poppler() { # tool...
    local tool
    for tool in "$@"; do
        command -v "$tool" >/dev/null || { echo "$tool not found; install poppler-utils" >&2; exit 1; }
    done
}

check() { # description, then a command that must succeed
    local what="$1"; shift
    if "$@"; then echo "ok   $what"; else echo "FAIL $what" >&2; fail=1; fi
}

has() { grep -qF -- "$2" <<<"$1"; }
lacks() { ! has "$@"; }
quiet() { "$@" >/dev/null 2>&1; }
