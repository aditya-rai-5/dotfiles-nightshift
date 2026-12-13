#!/usr/bin/env bash
# waybar module: music icon while a player has a track (cyan playing, dim paused).
# Hidden when no player is open. Click opens the now-playing / cover panel.
command -v playerctl >/dev/null 2>&1 || exit 0
st=$(playerctl -a status 2>/dev/null)
title=$(playerctl metadata --format '{{title}} · {{artist}}' 2>/dev/null | sed 's/ · $//; s/[&<>"]//g' | cut -c1-80)
if [[ "$st" == *Playing* ]]; then
    printf '{"text":"󰎈","tooltip":"%s\\nclick: cover + controls · right-click: play/pause","class":"playing"}\n' "$title"
elif [[ "$st" == *Paused* ]]; then
    printf '{"text":"󰏤","tooltip":"%s (paused)\\nclick: cover + controls · right-click: play/pause","class":"paused"}\n' "$title"
else
    echo '{"text":""}'
fi
