#!/usr/bin/env bash
# Workspace overview (SUPER + D).
#  * quickshell installed → full-screen grid of every workspace with live window previews
#    (quickshell/overview/). Click a window to focus it, click a workspace to go there,
#    drag a window onto another workspace to move it, middle-click closes, type to search.
#  * otherwise            → rofi list of every window grouped by workspace; Enter jumps to it.
#
#   overview.sh           toggle (SUPER+D)
#   overview.sh --daemon  start the overview in the background (Hyprland autostart), so it opens instantly
set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"

QS_CFG="$NS/quickshell/overview"

if command -v qs >/dev/null 2>&1 && [[ -f "$QS_CFG/shell.qml" ]]; then
    qsc() { qs -p "$QS_CFG" "$@"; }
    start() { qsc --no-duplicate --daemonize >/dev/null 2>&1; }

    if [[ ${1:-} == --daemon ]]; then start; exit 0; fi
    qsc ipc call overview toggle >/dev/null 2>&1 && exit 0

    # not running yet (or crashed): start it and open as soon as it answers
    start
    for _ in {1..40}; do
        qsc ipc call overview open >/dev/null 2>&1 && exit 0
        sleep 0.05
    done
    notify "Overview" "Quickshell overview didn't start; showing the list. Log: qs log -p $QS_CFG" normal
fi
[[ ${1:-} == --daemon ]] && exit 0

# ── fallback: rofi list ────────────────────────────────────────────────────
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
