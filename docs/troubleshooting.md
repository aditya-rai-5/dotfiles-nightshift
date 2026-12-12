# Troubleshooting

Start here every time:

    ~/dotfiles-nightshift/install.sh          # re-links, validates everything, lists missing programs
    Hyprland --verify-config -c ~/.config/hypr/hyprland.lua

## After a change, nothing happened
| Changed | Apply with |
|---|---|
| `hypr/hyprland.lua` | `SUPER + R` (errors show as a red bar at the top of the screen) |
| waybar | `SUPER + SHIFT + R` (CSS reloads by itself on save) |
| notifications | `swaync-client -R -rs` |
| kitty | `ctrl + shift + F5` inside kitty |
| tmux | `prefix r` |
| zsh | `exec zsh` (alias `reload`) |
| rofi, scripts, hyprlock | nothing: read fresh every time they run |
| hypridle | `pkill hypridle; setsid -f hypridle` |
| autostart, environment, portals | log out and back in |

## Hyprland shows a red error bar
The config has a mistake. `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua` prints the
file and line. The config is **Lua** (Hyprland 0.56+ no longer reads `hyprland.conf`):
strings need quotes, table entries need commas.

If you can't fix it quickly: `cd ~/dotfiles-nightshift && git checkout hypr/hyprland.lua` then `SUPER + R`.

## Locked out of the desktop / black screen after login
Switch to a text console with `CTRL + ALT + F3`, log in, then:

    ~/dotfiles-nightshift/uninstall.sh                                   # remove NIGHTSHIFT links
    stow -d ~/Project/dotfiles -t ~ hypr waybar mako fuzzel foot kitty portal   # previous setup
    sudo systemctl restart sddm                                          # back to the login screen

## SUPER+D shows a list, not a grid of workspaces
On purpose. The official grid plugin (hyprexpo) was removed from hyprwm/hyprland-plugins on
2026-05-12 ("drop unmaintained plugins") and has no build for Hyprland 0.57. NIGHTSHIFT does not
install unreviewed third-party plugins, so SUPER+D lists every window grouped by workspace instead.
`hyprpm` and the official repo's plugins (all disabled) may be installed from an earlier attempt:
`hyprpm remove hyprland-plugins` and `sudo pacman -Rns hyprpm` clean them up.

## Clicking a workspace in waybar does nothing
Known limitation: waybar sends old-style commands (`dispatch workspace 2`) that Hyprland's Lua
config no longer understands. Scroll over the workspace icons, or use `SUPER + 1…0`.

## Sound
* Check: `wpctl status` (devices), `pactl info` (what browsers use).
* Browsers/Electron silent → `systemctl --user restart pipewire-pulse.socket pipewire-pulse.service`.
* Volume: keys, scroll on the bar's volume, or click it for pavucontrol.
* **Built-in microphone**: on this laptop (Realtek ALC257, Alder Lake) the codec's "internal mic"
  input returns digital garbage on the default `snd_hda_intel` driver; the real mic is most
  likely a DMIC that needs the SOF driver (`sof-firmware` is installed). That is a system change
  (`/etc/modprobe.d`, reboot) and is not made by NIGHTSHIFT. Headset mics on the jack work.

## No notifications / "mako is running"
Only one notification daemon can run. NIGHTSHIFT uses swaync; mako (old setup) must not run:
`pkill mako; setsid -f swaync`. After a fresh login only swaync starts, and
`~/.local/share/dbus-1/services/org.freedesktop.Notifications.service` (from `dbus/`) makes D-Bus start
swaync, never mako, if a notification arrives first. Uninstalling mako (`sudo pacman -Rns mako`) is safe.

## No sound in browser / Electron apps
`pipewire-pulse` missing: `./install-packages.sh`, then log out/in.

## `git push` / commits fail with "ssh: not found" or signing error
Your commits are signed with your SSH key, which needs `openssh`: `./install-packages.sh`.

## Screen sharing / file picker doesn't open
`xdg-desktop-portal-hyprland` missing (`./install-packages.sh`), then log out/in.

## Wi-Fi
Click the network module (or run `nmtui`) → "Activate a connection".
`nmcli device wifi list` and `nmcli device wifi connect "<SSID>" --ask` also work.

## Neovim
* First start downloads plugins (needs internet); wait for it, then `:Lazy` shows status.
* `:checkhealth` lists anything missing. `:Mason` shows tools Mason installed; language servers
  come from pacman on purpose (see `nvim/lua/plugins/lsp.lua`).
* Reset completely: `rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim` and start nvim again.

## Slow or warm laptop
* Glow off: `hypr/hyprland.lua` → `glow = { enabled = false, ... }`.
* Animations off: `animations = { enabled = false }`.
* Kind clusters start with Docker at every boot (~1.5 GB): `~/Project/dotfiles/system-tune.sh`.

## Where things log
    journalctl --user -b                 # user services
    cat $XDG_RUNTIME_DIR/hypr/*/hyprland.log | tail -50
    waybar -l debug                      # run in a terminal to see waybar errors
