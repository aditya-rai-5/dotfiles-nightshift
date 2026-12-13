#!/usr/bin/env bash
# NIGHTSHIFT installer: links this repo's configs into place. Safe to re-run.
#
#   ./install.sh            link everything, validate, print a report
#   ./install.sh --dry-run  only show what would change
#
# It never installs packages (see install-packages.sh), never touches /etc, never
# restarts Hyprland, never logs you out. Anything already at a target path is moved
# to ~/.local/state/nightshift/replaced/<time>/ (only created if something is moved).
set -uo pipefail

REPO="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/nightshift"
MANIFEST="$STATE/manifest"
DRY=0; [[ "${1:-}" == "--dry-run" ]] && DRY=1
TS="$(date +%Y%m%d-%H%M%S)"
REPLACED="$STATE/replaced/$TS"

# source (in repo)            target
LINKS=(
    ".                          .config/nightshift"
    "hypr                       .config/hypr"
    "waybar                     .config/waybar"
    "kitty                      .config/kitty"
    "rofi                       .config/rofi"
    "swaync                     .config/swaync"
    "tmux                       .config/tmux"
    "yazi                       .config/yazi"
    "lazygit                    .config/lazygit"
    "nvim                       .config/nvim"
    "starship/starship.toml     .config/starship.toml"
    "zsh/.zshrc                 .zshrc"
    "gtk/gtk.css                .config/gtk-3.0/gtk.css"
    "gtk/gtk.css                .config/gtk-4.0/gtk.css"
    "portal/hyprland-portals.conf .config/xdg-desktop-portal/hyprland-portals.conf"
    "dbus/org.freedesktop.Notifications.service .local/share/dbus-1/services/org.freedesktop.Notifications.service"
)
# Links left by the previous "lean" setup (~/Project/dotfiles) for apps NIGHTSHIFT
# no longer uses. Removed only if they still point into that repo; the repo itself is kept.
RETIRE=(.config/mako .config/fuzzel .config/foot)

c()    { printf '\033[1;35m::\033[0m \033[1m%s\033[0m\n' "$*"; }
ok()   { printf '   \033[32m✔\033[0m %s\n' "$*"; }
warn() { printf '   \033[33m!\033[0m %s\n' "$*"; WARN=$((WARN + 1)); }
bad()  { printf '   \033[31m✘\033[0m %s\n' "$*"; FAIL=$((FAIL + 1)); }
do_()  { if ((DRY)); then printf '   (dry-run) %s\n' "$*"; else "$@"; fi; }
WARN=0; FAIL=0

# ── 1. checks ──────────────────────────────────────────────────────────────
c "System"
[[ -f /etc/arch-release ]] && ok "Arch Linux" || { bad "not Arch Linux, stopping"; exit 1; }
if command -v Hyprland >/dev/null; then
    hv="$(Hyprland --version 2>/dev/null | awk 'NR==1{print $2}')"
    if [[ "$(printf '%s\n0.56.0\n' "$hv" | sort -V | head -1)" == "0.56.0" ]]; then
        ok "Hyprland $hv (Lua config)"
    else
        bad "Hyprland $hv is older than 0.56: this config is Lua-only. Stopping."; exit 1
    fi
else
    bad "Hyprland not installed. Stopping."; exit 1
fi
if "$REPO/install-packages.sh" --check >/dev/null 2>&1; then
    ok "all packages from packages.txt installed"
else
    warn "$("$REPO/install-packages.sh" --check | head -1)"
    warn "run ./install-packages.sh — configs are linked anyway; missing apps just won't start"
fi

# ── 2. retire old lean-setup links ─────────────────────────────────────────
c "Old links"
for t in "${RETIRE[@]}"; do
    if [[ -L "$HOME/$t" && "$(readlink -f "$HOME/$t")" == "$HOME/Project/dotfiles/"* ]]; then
        do_ rm -- "$HOME/$t"; ok "removed link ~/$t (pointed into ~/Project/dotfiles)"
    fi
done

# ── 3. link ────────────────────────────────────────────────────────────────
c "Linking"
moved=0
((DRY)) || { mkdir -p "$STATE"; : > "$MANIFEST.new"; }
for entry in "${LINKS[@]}"; do
    read -r src dst <<<"$entry"
    s="$(readlink -f "$REPO/$src")"; d="$HOME/$dst"
    if [[ -L "$d" && "$(readlink -f "$d")" == "$s" ]]; then
        ok "~/$dst"
    else
        if [[ -e "$d" || -L "$d" ]]; then
            do_ mkdir -p "$REPLACED/$(dirname "$dst")"
            do_ mv -- "$d" "$REPLACED/$dst"
            moved=1; ok "~/$dst  (old one moved to replaced/$TS/)"
        fi
        do_ mkdir -p "$(dirname "$d")"
        do_ ln -s "$s" "$d"
        ok "~/$dst → ${s/#$HOME/\~}"
    fi
    ((DRY)) || echo "$dst" >> "$MANIFEST.new"
done
((DRY)) || mv "$MANIFEST.new" "$MANIFEST"
((moved)) && ok "replaced files kept in ${REPLACED/#$HOME/\~}"

# ── 4. first-run state ─────────────────────────────────────────────────────
c "State"
if [[ ! -e "$STATE/wallpaper.png" ]]; then
    do_ ln -sfn "$REPO/themes/wallpaper/nightcity.png" "$STATE/wallpaper.png"; ok "default wallpaper: nightcity.png"
else
    ok "wallpaper: $(readlink -f "$STATE/wallpaper.png" | sed "s|^$HOME|~|")"
fi
((DRY)) || mkdir -p "$HOME/Pictures/Screenshots"
# Firefox opens every link: xdg-open, terminals, Electron apps (VS Code, Discord…), gh, lazygit
if [[ -f /usr/share/applications/firefox.desktop ]] && command -v xdg-mime >/dev/null; then
    do_ xdg-mime default firefox.desktop text/html application/xhtml+xml \
        x-scheme-handler/http x-scheme-handler/https x-scheme-handler/about x-scheme-handler/unknown
    ok "default browser: Firefox"
else
    warn "firefox not installed: default browser not set (sudo pacman -S firefox)"
fi

# ── 5. validate ────────────────────────────────────────────────────────────
c "Validation"
if out="$(Hyprland --verify-config -c "$REPO/hypr/hyprland.lua" 2>&1 | sed -n '/Config parsing result/,$p' | tail -n +3)" && [[ "$out" == *"config ok"* ]]; then
    ok "hyprland.lua: config ok"
else
    bad "hyprland.lua: $out"
fi
python3 -I - "$REPO/waybar/config.jsonc" <<'PY' && ok "waybar config.jsonc: valid JSONC" || bad "waybar config.jsonc invalid"
import json, re, sys
src = open(sys.argv[1]).read()
src = re.sub(r'^\s*//.*$', '', src, flags=re.M)
json.loads(src)
PY
python3 -I -m json.tool "$REPO/swaync/config.json" >/dev/null && ok "swaync config.json: valid JSON" || bad "swaync config.json invalid"
for t in starship/starship.toml yazi/yazi.toml yazi/theme.toml; do
    python3 -I -c 'import sys,tomllib; tomllib.load(open(sys.argv[1],"rb"))' "$REPO/$t" && ok "$t: valid TOML" || bad "$t invalid TOML"
done
if command -v tmux >/dev/null; then
    tmux -L nightshift-check -f /dev/null start-server \; source-file "$REPO/tmux/tmux.conf" \; kill-server 2>/dev/null \
        && ok "tmux.conf parses" || bad "tmux.conf has errors"
else warn "tmux not installed: tmux.conf not checked"; fi
if command -v zsh >/dev/null; then zsh -n "$REPO/zsh/.zshrc" && ok ".zshrc syntax ok" || bad ".zshrc syntax error"
else warn "zsh not installed: .zshrc not checked"; fi
for f in "$REPO"/scripts/*.sh "$REPO"/waybar/scripts/*.sh "$REPO"/*.sh; do
    bash -n "$f" || bad "syntax error: ${f#$REPO/}"
done && ok "all shell scripts: bash -n ok"
if command -v kitty >/dev/null; then
    kout=$(kitty +runpy 'from kitty.config import load_config; import sys; load_config(sys.argv[-1])' "$REPO/kitty/kitty.conf" 2>&1)
    grep -qiE 'error|unknown|ignor|invalid' <<<"$kout" \
        && warn "kitty.conf: kitty reported unknown options" || ok "kitty.conf loads"
else warn "kitty not installed: kitty.conf not checked"; fi
if command -v rofi >/dev/null; then
    rofi -config "$REPO/rofi/config.rasi" -dump-config >/dev/null 2>&1 && ok "rofi config.rasi parses" || bad "rofi config.rasi has errors"
else warn "rofi not installed: config.rasi not checked"; fi

c "Programs NIGHTSHIFT starts"
for b in kitty rofi waybar swaync swaybg hypridle hyprlock cliphist wl-paste grim slurp satty hyprpicker \
         brightnessctl wpctl playerctl qs cava jq yazi btop nvim tmux zsh starship lazygit lazydocker pavucontrol \
         /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 gnome-keyring-daemon; do
    command -v "$b" >/dev/null 2>&1 && ok "$b" || warn "missing: $b"
done

c "Leftovers"
# (NIGHTSHIFT's own overview runs as "qs -p …/quickshell/overview"; only other Quickshell configs count)
qs_other=$(pgrep -af '(^|/)(qs|quickshell)( |$)' 2>/dev/null)
qs_other=$(grep -v '/quickshell/overview' <<<"$qs_other")
if [[ -n "$qs_other" ]]; then warn "another Quickshell config (end-4?) is still running"; else ok "no end-4 Quickshell process"; fi
grep -rlsE 'illogical-impulse|qs -c ii' "$REPO/hypr" "$REPO/waybar" "$REPO/zsh" >/dev/null && bad "end-4 reference found in NIGHTSHIFT configs" || ok "no end-4 references in NIGHTSHIFT configs"
n=$(pgrep -cx mako); ((n)) && warn "mako is running now: after re-login swaync replaces it (two daemons can't both own notifications)" || true

echo
if ((FAIL)); then printf '\033[31mFinished with %d error(s), %d warning(s).\033[0m\n' "$FAIL" "$WARN"; exit 1; fi
printf '\033[32mDone\033[0m (%d warning(s)). Log out and back in to start NIGHTSHIFT.\n' "$WARN"
printf 'Undo: %s/uninstall.sh\n' "$REPO"
