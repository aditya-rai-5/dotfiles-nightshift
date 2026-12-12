#!/usr/bin/env bash
# Workspace overview (SUPER + D).
# Every window grouped by workspace in rofi; type to filter, Enter jumps to it, SUPER+D again closes.
# (The hyprexpo grid plugin was dropped upstream for Hyprland 0.57; see the GitHub issues.)
set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"

need jq rofi
pkill -x rofi && exit 0          # pressing SUPER+D again closes it

active=$(hyprctl activeworkspace -j | jq -r .id)
rows=$(hyprctl clients -j | jq -r --arg a "$active" '
    map(select(.workspace.id > 0 or .workspace.name == "special:scratch"))
    | sort_by(.workspace.id, .at[1], .at[0])[]
    | [ .address,
        (if .workspace.id < 0 then "S" else (.workspace.id|tostring) end),
        (if (.workspace.id|tostring) == $a then "●" else " " end),
        .class, .title ] | @tsv')
[[ -z "$rows" ]] && { notify "Overview" "No open windows"; exit 0; }

choice=$(printf '%s\n' "$rows" | awk -F'\t' '{
        cls = $4; sub(/^.*\./, "", cls)            # com.microsoft.VSCode -> VSCode
        printf "%s\t%s %-2s │ %-14.14s │ %s\n", $1, $3, $2, cls, substr($5, 1, 70) }' \
    | rofi -dmenu -i -p "workspaces" -display-columns 2 -display-column-separator '\t' \
           -theme-str 'window { width: 860px; } listview { lines: 12; }' \
           -mesg "● current workspace · type to filter by app or title · Enter jumps there") || exit 0

addr=${choice%%$'\t'*}
hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null
