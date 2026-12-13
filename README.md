# N I G H T S H I F T

A minimal, keyboard-driven, cyberpunk Hyprland workstation for backend, Go, C/C++, Python, Rust
and systems work on Arch Linux. Neon on black, but quiet: one accent per job, no blur,
no shadows, nothing running in the background that doesn't have to.

![wallpaper](themes/wallpaper/nightcity.png)

## What's in it

| Role | Program | Config |
|---|---|---|
| Compositor | Hyprland 0.57 (Lua config) | `hypr/hyprland.lua` |
| Lock / idle | hyprlock, hypridle | `hypr/hyprlock.conf`, `hypr/hypridle.conf` |
| Bar | waybar | `waybar/` |
| Notifications + control center | swaync | `swaync/` |
| Launcher + all menus | rofi | `rofi/config.rasi` |
| Wallpaper | swaybg + procedural Night City generator | `themes/wallpaper/` |
| Terminal | kitty | `kitty/kitty.conf` |
| Multiplexer | tmux (no plugins) | `tmux/tmux.conf` |
| Shell + prompt | zsh (no framework) + starship | `zsh/.zshrc`, `starship/starship.toml` |
| Editor | Neovim + LazyVim (Telescope) | `nvim/` |
| Files / git / docker TUIs | yazi (status bar shows free SSD space: `yazi/init.lua`), lazygit (+ delta), lazydocker | `yazi/`, `lazygit/` |
| GTK apps | adw-gtk3 recolored | `gtk/gtk.css` |
| Helper scripts | screenshots, clipboard, wallpaper, power menu, keybind help, system info | `scripts/` |

**Running all the time:** Hyprland, waybar, swaync, swaybg, hypridle, cliphist watcher, polkit
agent, gnome-keyring. Everything else starts when you press its key.

## Architecture

```
~/dotfiles-nightshift/          ← this git repo (edit here)
        │  install.sh makes symlinks:
        ├── hypr/      → ~/.config/hypr          waybar/  → ~/.config/waybar
        ├── kitty/     → ~/.config/kitty         rofi/    → ~/.config/rofi
        ├── swaync/    → ~/.config/swaync        tmux/    → ~/.config/tmux
        ├── nvim/      → ~/.config/nvim          yazi/    → ~/.config/yazi
        ├── lazygit/   → ~/.config/lazygit       zsh/.zshrc → ~/.zshrc
        ├── starship/starship.toml → ~/.config/starship.toml
        ├── gtk/gtk.css → ~/.config/gtk-{3,4}.0/gtk.css
        ├── portal/    → ~/.config/xdg-desktop-portal/hyprland-portals.conf
        ├── dbus/      → ~/.local/share/dbus-1/services/  (notifications always start swaync)
        └── (repo root) → ~/.config/nightshift   (scripts + themes are found through this)

~/.local/state/nightshift/      ← runtime state (not in git)
        ├── wallpaper.png       link to the current wallpaper (bar + lock screen use it)
        ├── manifest            what install.sh linked (uninstall.sh reads it)
        └── replaced/<time>/    anything install.sh moved out of the way
```

Because the targets are symlinks, **editing a file in this repo changes the live config**.
Then reload the piece you changed (table in `docs/troubleshooting.md`).

## Install
Full detail: [docs/installation.md](docs/installation.md).

    cd ~/dotfiles-nightshift
    ./install-packages.sh     # official-repo packages, asks for sudo; marks them explicit
    chsh -s /usr/bin/zsh      # zsh as login shell
    ./install.sh              # link + validate (try --dry-run first)
    # log out, log back in

## Updating
* **Your own changes:** edit in `~/dotfiles-nightshift`, reload, then `git commit`.
* **New file in an existing folder** (e.g. a script): nothing to do, the folder is linked.
* **New package** in `packages.txt`: `./install-packages.sh`.
* **New config folder:** add a line to `LINKS` in `install.sh`, run `./install.sh`.
* **System:** `update` (= `sudo pacman -Syu`). Neovim plugins: `:Lazy update`.
* **Another machine:** `git clone` to `~/dotfiles-nightshift`, then the install steps.

## Removing NIGHTSHIFT

    ~/dotfiles-nightshift/uninstall.sh            # removes only links that point into this repo
    ~/dotfiles-nightshift/uninstall.sh --restore  # ...and puts back what install.sh moved aside

## Restoring the original backup
Everything from before NIGHTSHIFT (end-4 leftovers, the lean setup, shell files, package lists)
is in `~/NIGHTSHIFT_BACKUP_20261212-221855/` (read-only, checksum-verified). Its `RESTORE.md`
explains each folder. To go back to the previous lean setup:

    ~/dotfiles-nightshift/uninstall.sh
    stow -d ~/Project/dotfiles -t ~ hypr waybar mako fuzzel foot kitty portal
    # log out / in

## Changing the theme
The palette and the file that holds each app's colors are in
[themes/colors.md](themes/colors.md), including a one-line recolor command.
Turn the window glow off in `hypr/hyprland.lua` (`decoration.glow.enabled = false`).

## Changing the wallpaper
* `SUPER + W` picks from `themes/wallpaper/`, `~/Pictures/Wallpapers`, `~/.local/share/backgrounds`.
* `~/.config/nightshift/scripts/wallpaper.sh generate` renders a **new random city** at your
  screen size (`generate 42` for a specific seed).
* `wallpaper.sh set /path/to/image.png` for any image. The lock screen uses the same image.
* The big clock on the wallpaper (same style as the lock screen) is `quickshell/overview/DesktopClock.qml`:
  change size, position or date format there; delete the `DesktopClock {}` line in `shell.qml` to hide it.
  It sits under every window, so you see it on empty workspaces. Under it: a greeting, and while music
  or a video plays (Spotify, Firefox, mpv…), a now-playing card with previous / play-pause / next.

## Audio visualizer
While sound plays, neon bars dance on the grid "floor" at the bottom of the wallpaper
(`quickshell/overview/Visualizer.qml`, analysis by `cava` with `quickshell/overview/cava.conf`).
cava only runs while something plays. Change `floorFraction` (how high the floor is: 0.2 = bottom
20% of the screen, made for nightcity.png), and `bars` / `framerate` in `cava.conf`.
Delete the `Visualizer {}` line in `quickshell/overview/shell.qml` to turn it off.
A mini version sits next to the clock in waybar (`waybar/scripts/cava.sh` + `cava.conf`), hidden while
nothing plays; remove `"custom/cava"` from `modules-center` in `waybar/config.jsonc` to drop it.
Next to it a ♪ icon (⏸ when paused) stays while a player is open. **Click either** for the now-playing panel (`quickshell/overview/MediaPopup.qml`): art, title, artist, which app
is playing, a seek bar (click to jump), previous / play-pause / next and **open** (jumps to the app's window);
several players get chips to switch. Right-click: play/pause · scroll: previous/next track · Esc or click outside closes.

## Sidebar (SUPER+N, or the bell in the bar)
The swaync control center on the right (`swaync/config.json`, `swaync/style.css`):
* **Toggles**: Wi-Fi, Bluetooth, Airplane mode, Mic off, Night light (warmer screen), Caffeine
  (no auto lock / screen off / suspend). Lit purple = on. All run `scripts/toggle.sh`.
* **Sliders**: volume (arrow: per-app volume) and screen brightness. The brightness slider is set to
  this laptop's `nvidia_wmi_ec_backlight`; on another machine change `backlight.device`
  (`ls /sys/class/backlight`).
* **Power profile** menu: power saver / balanced / performance.
* **Buttons**: Wi-Fi networks, Bluetooth devices, audio mixer, screenshot, wallpaper, lock, power, keybinds.
* Media player, do-not-disturb, notifications.

## Volume / brightness pop-up
Changing volume, mic mute or brightness shows a pill at the bottom of the screen for ~1.5 s
(`quickshell/overview/Osd.qml`). Volume follows PipeWire, so the keys, scrolling on waybar and
pavucontrol all show it. Delete the `Osd {}` line in `quickshell/overview/shell.qml` to turn it off.

## Browser: Firefox
Firefox is the browser for `SUPER+B` and `SUPER+Space`, and the default for every link
(`xdg-open`, terminal links, VS Code/Electron apps, `gh`): `install.sh` sets it with `xdg-mime`,
Hyprland and zsh export `BROWSER=firefox`. Check: `xdg-mime query default x-scheme-handler/https`.
To use another browser, change `browser` at the top of `hypr/hyprland.lua`, `BROWSER` in
`zsh/.zshrc`, and the `xdg-mime` line in `install.sh` (its `.desktop` name).
In Firefox: `Ctrl+Shift+A` add-ons, `Ctrl+L` address bar, `Ctrl+Tab` switch tabs.

Brave is no longer used, but `scripts/brave-setup.sh` (vertical tabs on the right) still works if you go back to it.

## Customizing keybindings
All binds are in the KEYBINDINGS section of `hypr/hyprland.lua`, one line each:

    bind("SUPER + Return", run(terminal), "Apps: Terminal (kitty)")
    --    keys              action         description (shown by SUPER + /)

Change the keys, save, press `SUPER + R`. Check for clashes with `SUPER + /`.
Full list: [docs/keybindings.md](docs/keybindings.md). Neovim (every key + how to add plugins/keymaps): [docs/neovim.md](docs/neovim.md).

## Scripts (`scripts/`)
| Script | Does | Bound to |
|---|---|---|
| `screenshot.sh area\|screen\|window\|edit` | grim + slurp; copies to clipboard, saves to `~/Pictures/Screenshots`; `edit` opens satty | `SUPER+SHIFT+S`, `Print`, `SHIFT+Print`, `SUPER+Print`, `SUPER+SHIFT+E` |
| `clipboard.sh [wipe]` | cliphist history in rofi; `wipe` clears it | `SUPER+V` |
| `wallpaper.sh restore\|set\|pick\|generate` | swaybg wallpaper, remembered across logins | autostart, `SUPER+W` |
| `toggle.sh <name> get\|set\|on\|off\|flip` | sidebar toggles: `wifi` `bluetooth` `airplane` `mic` `nightlight` `caffeine`; `toggle.sh power get\|set <profile>\|cycle` | sidebar, waybar |
| `wifi.sh` | rofi Wi-Fi picker (NetworkManager): connect, password, disconnect, on/off, rescan | `SUPER+SHIFT+W`, click network |
| `bluetooth.sh` | rofi Bluetooth picker: connect / disconnect / pair, scan, on/off, battery % | `SUPER+SHIFT+B`, click ᛒ |
| `powermenu.sh` | lock / suspend / log out / reboot / shut down (confirms the last three) | `SUPER+SHIFT+Escape`, ⏻ |
| `keybinds.sh` | searchable list of all described binds, read live from Hyprland | `SUPER+/` |
| `qs-ipc.sh <target> <function>` | talk to the Quickshell daemon (overview, OSD, media panel); restarts it and retries if it is down or lost a part | waybar clicks, brightness keys, `overview.sh` |
| `overview.sh [--daemon]` | workspace overview: grid of all workspaces with live window previews (Quickshell, `quickshell/overview/`); rofi window list if quickshell is missing | `SUPER+D` |
| `web-search.sh` | rofi search box → Firefox: words go to Brave Search, URLs/domains open directly, `!bangs`, `go`/`rs`/`man`/`ap <name>` shortcuts, `chatgpt`/`gpt`/`claude`/`gemini <question>` asks that AI; remembers recent searches | `SUPER+Space` |
| `brave-setup.sh [--check\|--undo]` | (only if you use Brave) vertical tabs on the right (edits only those keys in the profile, saves a copy first, refuses while Brave runs) | — |
| `system-info.sh` | host, kernel, load, temperature, RAM, disk, battery, IP, docker | `SUPER+I` |
| `waybar/scripts/containers.sh` | running container count; hidden (and never starts dockerd) when Docker is off | waybar, every 15 s |
| `lib.sh` | shared helpers: `need` (missing-command notification), `notify`, `menu` | — |

Every script checks its commands first and shows a notification naming anything missing.

## Shell extras
`ll`, `lt` (tree), `gs`, `gl` (graph log), `gdiff` (delta), `lg` (lazygit), `lzd` (lazydocker),
`v`, `t`, `update`, `k`, `dc`, `dps`, plus:

* `tm [name]` — attach/create a tmux session named after the current directory
* `p` — fuzzy-pick a project in `~/Project`, cd there, open its tmux session
* `clone-fork owner/repo` — fork + clone + `upstream` remote via `gh`
* `gsync` — rebase onto upstream's default branch

## Troubleshooting
[docs/troubleshooting.md](docs/troubleshooting.md). Includes how to get back to a working
desktop from a text console (`CTRL+ALT+F3`).
