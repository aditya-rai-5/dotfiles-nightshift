#!/usr/bin/env bash
# Quick toggles for the sidebar (swaync control center, SUPER+N) and waybar.
#   toggle.sh <name> get           prints true / false (is it on?)
#   toggle.sh <name> set           on/off from $SWAYNC_TOGGLE_STATE (what swaync passes)
#   toggle.sh <name> on|off|flip
# names: wifi · bluetooth · airplane · mic (true = muted) · nightlight · caffeine (true = never sleep)
#   toggle.sh power get|set <power-saver|balanced|performance>|cycle   (power profile)
set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"

name=${1:-}; op=${2:-flip}

# ── power profile (power-profiles-daemon over D-Bus; powerprofilesctl needs python-gobject) ──
PP=(net.hadess.PowerProfiles /net/hadess/PowerProfiles net.hadess.PowerProfiles ActiveProfile)
if [[ $name == power ]]; then
    cur=$(busctl get-property "${PP[@]}" 2>/dev/null | awk -F'"' '{print $2}')
    case "$op" in
        get) echo "${cur:-unknown}" ;;
        set) busctl set-property "${PP[@]}" s "${3:?profile}" && notify "Power profile" "${3}" low ;;
        cycle)
            case "$cur" in power-saver) next=balanced ;; balanced) next=performance ;; *) next=power-saver ;; esac
            busctl set-property "${PP[@]}" s "$next" && notify "Power profile" "$next" low ;;
    esac
    exit 0
fi

is_on() {
    case "$name" in
        wifi)       [[ "$(nmcli radio wifi 2>/dev/null)" == enabled ]] ;;
        bluetooth)  grep -q 'Powered: yes' <<<"$(bluetoothctl show 2>/dev/null)" ;;
        airplane)   [[ "$(nmcli radio wifi 2>/dev/null)" == disabled ]] && ! grep -q 'Powered: yes' <<<"$(bluetoothctl show 2>/dev/null)" ;;
        mic)        grep -q MUTED <<<"$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null)" ;;
        nightlight) pgrep -x hyprsunset >/dev/null ;;
        caffeine)   ! pgrep -x hypridle >/dev/null ;;
        *) echo "unknown toggle: $name" >&2; exit 2 ;;
    esac
}

turn() { # on|off
    local want=$1
    case "$name" in
        wifi)      nmcli radio wifi "$want" ;;
        bluetooth) [[ $want == on ]] && rfkill unblock bluetooth 2>/dev/null; bluetoothctl power "$want" >/dev/null ;;
        airplane)
            if [[ $want == on ]]; then nmcli radio all off; bluetoothctl power off >/dev/null
            else nmcli radio all on; rfkill unblock bluetooth 2>/dev/null; bluetoothctl power on >/dev/null; fi ;;
        mic)
            if ! wpctl inspect @DEFAULT_AUDIO_SOURCE@ >/dev/null 2>&1; then
                notify "Microphone" "No microphone found (wpctl status → Sources is empty)" normal; return
            fi
            wpctl set-mute @DEFAULT_AUDIO_SOURCE@ "$([[ $want == on ]] && echo 1 || echo 0)" ;;
        nightlight)
            if [[ $want == on ]]; then
                need hyprsunset
                pgrep -x hyprsunset >/dev/null || setsid -f hyprsunset -t 4500 >/dev/null 2>&1
            else pkill -x hyprsunset; fi ;;
        caffeine)  # never sleep = stop the idle daemon (screen lock/off/suspend); off = start it again
            if [[ $want == on ]]; then pkill -x hypridle; notify "Caffeine on" "No auto lock / screen off / suspend" low
            else pgrep -x hypridle >/dev/null || setsid -f hypridle >/dev/null 2>&1; notify "Caffeine off" "Auto lock is back" low; fi ;;
    esac
}

case "$op" in
    get)  is_on && echo true || echo false ;;
    set)  [[ "${SWAYNC_TOGGLE_STATE:-}" == true ]] && turn on || turn off ;;
    on|off) turn "$op" ;;
    flip) is_on && turn off || turn on ;;
    *) echo "usage: $0 <name> get|set|on|off|flip" >&2; exit 2 ;;
esac
