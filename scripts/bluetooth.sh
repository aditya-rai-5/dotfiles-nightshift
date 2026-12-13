#!/usr/bin/env bash
# Bluetooth menu (rofi): turn on/off, scan, connect / disconnect / pair devices.
# Pick a device: connected → disconnect · paired → connect · new → pair + trust + connect.
# Opened from the sidebar (SUPER+N), the waybar bluetooth icon, or SUPER+SHIFT+B.
set -uo pipefail
HERE="$(dirname "$(readlink -f "$0")")"
. "$HERE/lib.sh"
need bluetoothctl rofi
pkill -x rofi && exit 0

powered() { grep -q 'Powered: yes' <<<"$(bluetoothctl show 2>/dev/null)"; }
pick() { rofi -dmenu -i -p "$1" -no-custom -display-columns 2 -display-column-separator '\t' \
              -theme-str 'window { width: 560px; } listview { lines: 10; }' ${2:+-mesg "$2"}; }

icon_for() { # bluetoothctl "Icon:" value → nerd font glyph
    case "$1" in
        audio-headset|audio-headphones) echo "󰋋" ;; audio-card|audio-speakers) echo "󰓃" ;;
        input-mouse) echo "󰍽" ;; input-keyboard) echo "󰌌" ;; input-gaming) echo "󰊴" ;;
        phone) echo "󰏲" ;; computer) echo "󰟀" ;; *) echo "󰂯" ;;
    esac
}

while :; do
    if ! powered; then
        choice=$(printf 'on\t󰂯  turn bluetooth on\n' | pick "bluetooth" "bluetooth is off") || exit 0
        "$HERE/toggle.sh" bluetooth on; sleep 1.5
        continue
    fi

    rows=$'off\t󰂲  turn bluetooth off\nscan\t󰂰  scan for new devices (10 s)\n'
    while read -r _ mac name; do
        [[ -z "$mac" ]] && continue
        info=$(bluetoothctl info "$mac" 2>/dev/null)
        ic=$(icon_for "$(awk -F': ' '/Icon:/{print $2}' <<<"$info")")
        bat=$(awk -F'[()]' '/Battery Percentage/{print "  " $2 "%"}' <<<"$info")
        if grep -q 'Connected: yes' <<<"$info"; then state="● connected$bat"
        elif grep -q 'Paired: yes' <<<"$info"; then state="paired"
        else state="new"; fi
        rows+="$mac"$'\t'"$ic  $name  ·  $state"$'\n'
    done < <(bluetoothctl devices 2>/dev/null)

    choice=$(printf '%s' "$rows" | pick "bluetooth" "connected → disconnect · paired → connect · new → pair") || exit 0
    key=${choice%%$'\t'*}
    case "$key" in
        off)  "$HERE/toggle.sh" bluetooth off; exit 0 ;;
        scan) notify "Bluetooth" "Scanning for 10 seconds…" low
              bluetoothctl --timeout 10 scan on >/dev/null 2>&1
              continue ;;
    esac

    mac=$key
    name=$(bluetoothctl info "$mac" | awk -F': ' '/Name:/{print $2; exit}')
    info=$(bluetoothctl info "$mac")
    if grep -q 'Connected: yes' <<<"$info"; then
        bluetoothctl disconnect "$mac" >/dev/null && notify "Bluetooth" "Disconnected $name" low
    else
        if ! grep -q 'Paired: yes' <<<"$info"; then
            notify "Bluetooth" "Pairing $name…" low
            bluetoothctl --timeout 20 pair "$mac" >/dev/null 2>&1
            bluetoothctl trust "$mac" >/dev/null 2>&1
        fi
        if grep -q 'Connection successful' <<<"$(bluetoothctl --timeout 15 connect "$mac" 2>&1)"; then
            notify "Bluetooth" "Connected $name"
        else
            notify "Bluetooth" "Couldn't connect $name (is it on and in pairing mode?)" normal
        fi
    fi
    exit 0
done
