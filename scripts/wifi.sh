#!/usr/bin/env bash
# Wi-Fi menu (rofi, NetworkManager): turn on/off, rescan, connect / disconnect.
# Pick a network: connected → disconnect · saved → connect · new → asks the password.
# Opened from the sidebar (SUPER+N) and by clicking the waybar network module.
set -uo pipefail
HERE="$(dirname "$(readlink -f "$0")")"
. "$HERE/lib.sh"
need nmcli rofi
pkill -x rofi && exit 0

pick() { rofi -dmenu -i -p "$1" -no-custom -display-columns 2 -display-column-separator '\t' \
              -theme-str 'window { width: 560px; } listview { lines: 12; }' ${2:+-mesg "$2"}; }
bars() { # signal 0..100 → wifi strength glyph
    if (( $1 >= 75 )); then echo "󰤨"; elif (( $1 >= 50 )); then echo "󰤥"; elif (( $1 >= 25 )); then echo "󰤢"; else echo "󰤟"; fi
}

rescan=no
while :; do
    if [[ "$(nmcli radio wifi)" != enabled ]]; then
        printf 'on\t󰖩  turn wi-fi on\n' | pick "wi-fi" "wi-fi is off" >/dev/null || exit 0
        nmcli radio wifi on; sleep 2; rescan=yes
        continue
    fi

    rows=$'off\t󰖪  turn wi-fi off\nrescan\t󰑐  rescan\nnmtui\t󰒓  advanced (nmtui: hidden networks, VPN, IP settings)\n'
    saved=$(nmcli -g NAME,TYPE connection show | awk -F: '$2 ~ /wireless/ {print $1}')
    # -g escapes ":" inside fields as "\:"; SSID is last so everything after the 3rd field is the name
    while IFS= read -r line; do
        inuse=${line%%:*}; rest=${line#*:}
        signal=${rest%%:*}; rest=${rest#*:}
        sec=${rest%%:*}; ssid=${rest#*:}; ssid=${ssid//\\:/:}
        [[ -z "$ssid" ]] && continue
        lock=""; [[ -n "$sec" && "$sec" != "--" ]] && lock="󰌾"
        if [[ "$inuse" == "*" ]]; then state="● connected"
        elif grep -qxF -- "$ssid" <<<"$saved"; then state="saved"
        else state=""; fi
        rows+="net:$ssid"$'\t'"$(bars "$signal")  $ssid  $lock  ${state:+·  $state}"$'\n'
    done < <(nmcli -g IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan "$rescan" | awk '!seen[$0]++')
    rescan=no

    choice=$(printf '%s' "$rows" | pick "wi-fi" "connected → disconnect · saved → connect · new → password") || exit 0
    key=${choice%%$'\t'*}
    case "$key" in
        off)    nmcli radio wifi off; exit 0 ;;
        rescan) rescan=yes; continue ;;
        nmtui)  setsid -f kitty --class float -e nmtui >/dev/null 2>&1; exit 0 ;;
    esac

    ssid=${key#net:}
    if [[ "$choice" == *"● connected"* ]]; then
        nmcli connection down id "$ssid" >/dev/null 2>&1 && notify "Wi-Fi" "Disconnected from $ssid" low
    elif grep -qxF -- "$ssid" <<<"$saved"; then
        nmcli connection up id "$ssid" >/dev/null 2>&1 && notify "Wi-Fi" "Connected to $ssid" \
            || notify "Wi-Fi" "Couldn't connect to $ssid" normal
    else
        if [[ "$choice" == *"󰌾"* ]]; then
            pw=$(rofi -dmenu -password -p "password" -mesg "$ssid" -theme-str 'window { width: 420px; } listview { lines: 0; }' < /dev/null) || exit 0
            # password goes in on stdin (--ask), so it never shows up in the process list
            out=$(printf '%s\n' "$pw" | nmcli --ask device wifi connect "$ssid" 2>&1)
        else
            out=$(nmcli device wifi connect "$ssid" 2>&1)
        fi
        if [[ "$out" == *successfully* ]]; then notify "Wi-Fi" "Connected to $ssid"
        else notify "Wi-Fi" "Couldn't connect to $ssid: ${out##*Error: }" normal; fi
    fi
    exit 0
done
