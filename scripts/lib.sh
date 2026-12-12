# shellcheck shell=bash
# Shared helpers for NIGHTSHIFT scripts. Sourced, not run.
NS="${NS:-$HOME/.config/nightshift}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/nightshift"
mkdir -p "$STATE"

# need cmd... : exit with a notification if a command is missing
need() {
    local c missing=()
    for c in "$@"; do command -v "$c" >/dev/null 2>&1 || missing+=("$c"); done
    ((${#missing[@]} == 0)) && return 0
    notify "NIGHTSHIFT" "Missing: ${missing[*]} (see ~/dotfiles-nightshift/packages.txt)" critical
    exit 1
}

notify() { # title body [urgency] [icon]
    command -v notify-send >/dev/null 2>&1 || { printf '%s: %s\n' "$1" "$2" >&2; return 0; }
    notify-send -a NIGHTSHIFT -u "${3:-normal}" ${4:+-i "$4"} "$1" "$2"
}

menu() { # prompt  (reads options on stdin)
    rofi -dmenu -i -p "$1" -no-custom
}
