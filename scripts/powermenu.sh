#!/usr/bin/env bash
# Power menu: lock / suspend / log out / reboot / shut down (asks to confirm the last three).
set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"
need rofi
confirm() { [[ "$(printf 'no\nyes' | menu "$1?")" == yes ]]; }
choice=$(printf '%s\n' "󰌾  lock" "󰤄  suspend" "󰍃  log out" "󰜉  reboot" "󰐥  shut down" | menu "power") || exit 0
case "$choice" in
*lock)      pidof hyprlock || hyprlock ;;
*suspend)   systemctl suspend ;;
*"log out") confirm "log out" && hyprctl dispatch 'hl.dsp.exit()' ;;
*reboot)    confirm "reboot" && systemctl reboot ;;
*"shut down") confirm "shut down" && systemctl poweroff ;;
esac
