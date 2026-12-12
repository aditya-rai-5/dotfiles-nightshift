#!/usr/bin/env bash
# One-time setup of the hyprexpo workspace overview (official hyprwm plugin), opened with SUPER+D.
# Run it yourself: it asks for your sudo password. Takes a few minutes (compiles).
#
# After every Hyprland update run:  hyprpm update
# Until you do, SUPER+D falls back to the window list automatically, nothing breaks.
set -euo pipefail
c() { printf '\033[1;35m::\033[0m \033[1m%s\033[0m\n' "$*"; }

c "1/4  hyprpm (Hyprland's plugin manager, official repo)"
pacman -Q hyprpm &>/dev/null || sudo pacman -S --needed hyprpm
sudo pacman -D --asexplicit hyprpm >/dev/null

c "2/4  Hyprland headers for $(Hyprland --version | awk 'NR==1{print $2}') (compiles, asks sudo)"
hyprpm update

c "3/4  Add the official plugin repo github.com/hyprwm/hyprland-plugins (answer y)"
hyprpm list 2>/dev/null | grep -q 'hyprland-plugins' || hyprpm add https://github.com/hyprwm/hyprland-plugins

c "4/4  Enable hyprexpo and load it now"
hyprpm enable hyprexpo
hyprpm reload -n

hyprctl plugin list | grep -qi hyprexpo && echo "hyprexpo loaded. Press SUPER+D." || { echo "hyprexpo did not load; see: hyprpm list"; exit 1; }
