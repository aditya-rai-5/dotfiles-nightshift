#!/usr/bin/env bash
# Every keybind that has a description, read live from Hyprland, searchable in rofi.
set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"
need jq rofi
hyprctl binds -j | jq -r '
  def mods: [ (if (.modmask/64|floor)%2==1 then "SUPER" else empty end),
              (if (.modmask/4 |floor)%2==1 then "CTRL"  else empty end),
              (if (.modmask/8 |floor)%2==1 then "ALT"   else empty end),
              (if  .modmask      %2==1     then "SHIFT" else empty end) ];
  .[] | select(.description != "")
      | "\((mods + [.key]) | join(" + "))\t\(.description)"' \
  | sort -t$'\t' -k2 -u | awk -F'\t' '{ printf "%-28s %s\n", $1, $2 }' \
  | rofi -dmenu -i -p "keys" -theme-str 'window { width: 900px; } listview { lines: 16; }' >/dev/null || true   # Esc is not an error
