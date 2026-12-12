#!/usr/bin/env bash
# Screenshots: always copied to the clipboard and saved to ~/Pictures/Screenshots.
#   screenshot.sh area | screen | window | edit (area, then annotate in satty)
set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"
need grim wl-copy
dir="$HOME/Pictures/Screenshots"; mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

geometry() {
    case "$1" in
    area|edit) need slurp; slurp -b '#080b1299' -c '#a855f7ff' -s '#a855f722' -w 2 ;;
    window)    need jq; hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"' ;;
    screen)    echo "" ;;
    esac
}

mode="${1:-area}"
case "$mode" in area|screen|window|edit) ;; *) sed -n '2,3p' "$0"; exit 1 ;; esac
geo=$(geometry "$mode") || exit 0          # Esc in slurp = cancel, no error
[[ "$mode" != screen && -z "$geo" ]] && exit 0

if [[ "$mode" == edit ]]; then
    need satty
    grim -g "$geo" - | satty --filename - --output-filename "$file" --copy-command wl-copy --early-exit
    exit 0
fi
if [[ -n "$geo" ]]; then grim -g "$geo" "$file"; else grim "$file"; fi || { notify "Screenshot" "grim failed" critical; exit 1; }
wl-copy --type image/png < "$file"
notify "Screenshot" "Copied · saved to ${file/#$HOME/\~}" normal "$file"
