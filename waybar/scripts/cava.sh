#!/usr/bin/env bash
# waybar module: mini audio visualizer next to the clock (▁▂▃▅▇ in purple → cyan).
# Mirrored like the one on the wallpaper floor: bass in the middle.
# Prints an empty line (module hidden) while nothing plays; only prints when the bars change.
command -v cava >/dev/null 2>&1 || exec sleep infinity     # not installed: stay hidden quietly
CFG="$(dirname "$(readlink -f "$0")")/cava.conf"
trap 'pkill -P $$ 2>/dev/null' EXIT                       # take cava + awk down with us

cava -p "$CFG" 2>/dev/null | awk -F';' '
BEGIN {
    split("▁ ▂ ▃ ▄ ▅ ▆ ▇ █", ch, " ")
    # 16 colors from purple #a855f7 to cyan #00e5ff
    for (i = 0; i < 16; i++) {
        t = i / 15
        col[i + 1] = sprintf("#%02x%02x%02x", 168 + (0 - 168) * t, 85 + (229 - 85) * t, 247 + (255 - 247) * t)
    }
}
{
    n = 0; loud = 0
    for (i = 1; i < NF; i++) { v[++n] = $i + 0; if (v[n] > 0) loud = 1 }
    out = ""
    if (loud) {
        k = 0
        for (i = n; i >= 1; i--) out = out "<span color=\"" col[++k] "\">" ch[v[i] + 1] "</span>"
        for (i = 1; i <= n; i++) out = out "<span color=\"" col[++k] "\">" ch[v[i] + 1] "</span>"
    }
    if (out != prev) { print out; fflush(); prev = out }
}'
