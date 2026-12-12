#!/usr/bin/env bash
# Clipboard history (cliphist) in rofi.
#   clipboard.sh        pick an entry and copy it again
#   clipboard.sh wipe   forget the whole history
set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"
need cliphist wl-copy rofi
if [[ "${1:-}" == wipe ]]; then cliphist wipe && notify "Clipboard" "History cleared"; exit 0; fi
sel=$(cliphist list | rofi -dmenu -i -p "clipboard" -display-columns 2) || exit 0
printf '%s' "$sel" | cliphist decode | wl-copy
