#!/usr/bin/env bash
# Brave: vertical tabs on the RIGHT side (native Brave feature, Brave ≥ 1.7x).
#   brave-setup.sh            apply (Brave must be closed: it rewrites its settings on exit)
#   brave-setup.sh --undo     put back the settings file saved before the last apply
#   brave-setup.sh --check    show the current values
# Only these keys in Default/Preferences are changed; a copy is saved first.
set -euo pipefail
PREFS="$HOME/.config/BraveSoftware/Brave-Browser/Default/Preferences"
SAVE="${XDG_STATE_HOME:-$HOME/.local/state}/nightshift/brave"
mkdir -p "$SAVE"

running() { pgrep -f '^/opt/brave-bin/brave|^/opt/brave.com/brave/brave|/usr/lib/brave' >/dev/null; }
[[ -f "$PREFS" ]] || { echo "No Brave profile at $PREFS (start Brave once first)."; exit 1; }

case "${1:-apply}" in
--check)
    python3 -I - "$PREFS" <<'PY'
import json, sys
t = json.load(open(sys.argv[1])).get("brave", {}).get("tabs", {})
for k in ("vertical_tabs_enabled", "vertical_tabs_on_right", "vertical_tabs_collapsed",
          "vertical_tabs_floating_enabled", "vertical_tabs_expanded_width"):
    print(f"{k:34} {t.get(k, '<default>')}")
PY
    exit 0 ;;
--undo)
    running && { echo "Close Brave first (it would overwrite the file on exit)."; exit 1; }
    last=$(ls -1t "$SAVE"/Preferences.* 2>/dev/null | head -1)
    [[ -n "$last" ]] || { echo "No saved copy in $SAVE"; exit 1; }
    cp -a "$last" "$PREFS" && echo "Restored $last"; exit 0 ;;
apply|"") ;;
*) sed -n '2,6p' "$0"; exit 1 ;;
esac

if running; then
    echo "Brave is running. Close it completely (all windows), then run this again."
    echo "Your tabs: Brave → Settings → On startup → 'Continue where you left off' keeps them,"
    echo "or press Ctrl+Shift+T after reopening."
    exit 1
fi

cp -a "$PREFS" "$SAVE/Preferences.$(date +%Y%m%d-%H%M%S)"
python3 -I - "$PREFS" <<'PY'
import json, os, sys, tempfile
p = sys.argv[1]
d = json.load(open(p))
tabs = d.setdefault("brave", {}).setdefault("tabs", {})
tabs.update({
    "vertical_tabs_enabled": True,          # tabs in a side bar
    "vertical_tabs_on_right": True,         # ...on the right
    "vertical_tabs_collapsed": False,       # start expanded (toggle button collapses to icons)
    "vertical_tabs_floating_enabled": True, # when collapsed, hovering expands it over the page
    "vertical_tabs_expanded_width": 240,
})
fd, tmp = tempfile.mkstemp(dir=os.path.dirname(p))
with os.fdopen(fd, "w") as f:
    json.dump(d, f, separators=(",", ":"))
json.load(open(tmp))                        # must still parse before it replaces the original
os.replace(tmp, p)
PY
echo "Done: vertical tabs on the right. Start Brave. (Undo: $0 --undo)"
