#!/usr/bin/env bash
# Remove NIGHTSHIFT's links (only links that point into this repo; nothing else).
#
#   ./uninstall.sh            remove the links
#   ./uninstall.sh --restore  also put back whatever install.sh moved aside (newest run first)
#
# Your full pre-NIGHTSHIFT backup (~/NIGHTSHIFT_BACKUP_*) is never touched.
# To go back to the previous lean setup afterwards:
#   stow -d ~/Project/dotfiles -t ~ hypr waybar mako fuzzel foot kitty portal
set -uo pipefail
REPO="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/nightshift"
MANIFEST="$STATE/manifest"

[[ -f "$MANIFEST" ]] || { echo "No manifest at $MANIFEST: nothing installed by install.sh."; exit 0; }

echo ":: Removing NIGHTSHIFT links"
while read -r dst; do
    d="$HOME/$dst"
    if [[ -L "$d" && "$(readlink -f "$d")" == "$REPO"* ]]; then
        rm -- "$d" && echo "   removed ~/$dst"
    elif [[ -e "$d" ]]; then
        echo "   kept ~/$dst (not a NIGHTSHIFT link)"
    fi
done < "$MANIFEST"
mv "$MANIFEST" "$MANIFEST.uninstalled-$(date +%Y%m%d-%H%M%S)"

if [[ "${1:-}" == "--restore" && -d "$STATE/replaced" ]]; then
    echo ":: Restoring files install.sh moved aside"
    # newest run first; an item already put back is not overwritten by an older copy
    for run in $(cd "$STATE/replaced" && printf "%s\n" * | sort -r); do
        for item in .zshrc .config/starship.toml .config/hypr .config/waybar .config/kitty .config/rofi .config/swaync \
                    .config/tmux .config/yazi .config/lazygit .config/nvim .config/gtk-3.0/gtk.css .config/gtk-4.0/gtk.css \
                    .config/xdg-desktop-portal/hyprland-portals.conf .config/nightshift \
                    .local/share/dbus-1/services/org.freedesktop.Notifications.service; do
            src="$STATE/replaced/$run/$item"
            if [[ -e "$src" || -L "$src" ]] && [[ ! -e "$HOME/$item" && ! -L "$HOME/$item" ]]; then
                mkdir -p "$(dirname "$HOME/$item")"; mv -- "$src" "$HOME/$item" && echo "   restored ~/$item (from $run)"
            fi
        done
    done
fi
echo "Done. Log out and back in."
