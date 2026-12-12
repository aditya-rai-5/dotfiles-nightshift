#!/usr/bin/env bash
# Wallpaper via swaybg. The current image is linked at ~/.local/state/nightshift/wallpaper.png
# (hyprlock uses the same file).
#   wallpaper.sh restore         set the saved wallpaper (or the default) — used at login
#   wallpaper.sh set FILE        use FILE
#   wallpaper.sh pick            choose from the lists below with rofi
#   wallpaper.sh generate [SEED] make a new procedural Night City image and use it
# Searched folders: ~/dotfiles-nightshift/themes/wallpaper, ~/Pictures/Wallpapers, ~/.local/share/backgrounds
set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"
CUR="$STATE/wallpaper.png"
DEFAULT="$NS/themes/wallpaper/nightcity.png"
DIRS=("$NS/themes/wallpaper" "$HOME/Pictures/Wallpapers" "$HOME/.local/share/backgrounds")

apply() {
    need swaybg
    [[ -f "$1" ]] || { notify "Wallpaper" "Not found: $1" critical; exit 1; }
    ln -sfn "$(readlink -f "$1")" "$CUR"
    pkill -x swaybg 2>/dev/null
    setsid -f swaybg -m fill -c '#080b12' -i "$CUR" >/dev/null 2>&1
}

case "${1:-restore}" in
restore) [[ -e "$CUR" ]] && apply "$CUR" || apply "$DEFAULT" ;;
set)     apply "${2:?usage: wallpaper.sh set FILE}" ;;
pick)
    need rofi
    choice=$(find "${DIRS[@]}" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null \
        | sort | sed "s|^$HOME|~|" | menu "wallpaper") || exit 0
    apply "${choice/#\~/$HOME}"
    ;;
generate)
    need python3
    seed="${2:-$RANDOM}"; out="$HOME/.local/share/backgrounds/nightcity-$seed.png"
    mkdir -p "${out%/*}"
    read -r w h < <(hyprctl monitors -j 2>/dev/null | python3 -I -c 'import json,sys; m=json.load(sys.stdin)[0]; print(m["width"], m["height"])' 2>/dev/null || echo "1920 1080")
    notify "Wallpaper" "Generating city #$seed (${w}x${h})…"
    python3 -I "$NS/themes/wallpaper/generate.py" "$out" "$w" "$h" "$seed" >/dev/null && apply "$out"
    ;;
*) sed -n '2,9p' "$0"; exit 1 ;;
esac
