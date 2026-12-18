# NIGHTSHIFT keybindings

`SUPER` is the Windows key. Press **SUPER + /** any time for a searchable list read live
from Hyprland (it shows the description written next to each bind in `hypr/hyprland.lua`).

## Apps
| Keys | Action |
|---|---|
| `SUPER + Return` | Terminal (kitty) |
| `SUPER + SHIFT + Return` | Floating terminal |
| **tap `SUPER`** (press and release alone) | App launcher (rofi); tap again to close |
| `SUPER + E` | File manager (yazi, floating) |
| `SUPER + B` | Firefox |
| `SUPER + Space` | **Search the web** → Firefox (words, URLs, `!gh` `!aw` `!yt` `!so` bangs, `go`/`rs`/`man`/`ap <name>`; start with `chatgpt`/`gpt`, `claude` or `gemini` to ask that AI) |
| `SUPER + G` | System monitor (btop, floating) |
| `SUPER + A` | Audio mixer (pavucontrol) |

## Tools
| Keys | Action |
|---|---|
| `SUPER + V` | Clipboard history |
| `SUPER + SHIFT + S` / `Print` | Screenshot of an area → clipboard + `~/Pictures/Screenshots` |
| `SHIFT + Print` | Screenshot of the whole screen |
| `SUPER + Print` | Screenshot of the active window |
| `SUPER + SHIFT + E` | Screenshot area, then annotate it (satty) |
| `SUPER + SHIFT + C` | Color picker → clipboard |
| `SUPER + W` | Pick wallpaper |
| `SUPER + I` | System info notification |
| `SUPER + N` | **Sidebar**: Wi-Fi / Bluetooth / Airplane / Mic / Night light / Caffeine toggles, volume + brightness sliders, power profile, Wi-Fi + Bluetooth pickers, media, notifications |
| `SUPER + SHIFT + B` | Bluetooth devices (connect, pair, scan, on/off) — also: click the ᛒ in the bar |
| `SUPER + SHIFT + W` | Wi-Fi networks (connect, password, on/off) — also: click the network in the bar |
| `SUPER + SHIFT + N` | Dismiss all notifications |
| `SUPER + SHIFT + M` | Now-playing panel (same as clicking the bar visualizer) |
| `SUPER + SHIFT + V` | Clear clipboard history |
| `SUPER + /` | Show all keybinds |

## Quick toggles (`SUPER + ALT + letter`, same switches as the sidebar)
| Keys | Action |
|---|---|
| `SUPER + ALT + N` | Night light |
| `SUPER + ALT + C` | Caffeine (no auto lock / screen off) |
| `SUPER + ALT + A` | Airplane mode (Wi-Fi + Bluetooth off) |
| `SUPER + ALT + M` | Mute microphone |
| `SUPER + ALT + P` | Cycle power profile (saver → balanced → performance) |
| `SUPER + ALT + D` | Do not disturb |

## Session
| Keys | Action |
|---|---|
| `SUPER + L` / `SUPER + Escape` | Lock screen |
| `SUPER + SHIFT + Escape` | Power menu (lock / suspend / log out / reboot / shut down) |
| `CTRL + SUPER + ALT + SHIFT + Delete` | **Shut down now**, no confirmation (save your work first) |
| `SUPER + R` | Reload Hyprland config |
| `SUPER + SHIFT + R` | Restart waybar, reload notifications |

> `SUPER + L` locks, so it no longer focuses right: use `SUPER + →` for that.
> `SUPER + SHIFT + L` (move) and `SUPER + CTRL + L` (resize) still work.

## Windows
| Keys | Action |
|---|---|
| `SUPER + Q` | Close window |
| `SUPER + SHIFT + Q` | Force kill window (frozen app) |
| `SUPER + F` | Fullscreen |
| `SUPER + M` | Maximize (keeps bar and gaps) |
| `SUPER + T` | Toggle floating |
| `SUPER + P` | Pin (floating window shows on every workspace) |
| `SUPER + O` | Flip split direction |
| `SUPER + C` | Center floating window |
| `SUPER + U` | Jump to urgent window (or the last one) |
| `ALT + Tab` | Cycle windows on this workspace |
| `SUPER + H / J / K` or arrows | Focus left / down / up / right (right is `SUPER + →` only; `SUPER + L` locks) |
| `SUPER + SHIFT + H / J / K / L` (or arrows) | Move window |
| `SUPER + CTRL + H / J / K / L` (or arrows) | Resize window (hold to repeat) |
| `SUPER + left mouse drag` | Move window |
| `SUPER + right mouse drag` | Resize window |
| `SUPER + .` / `SUPER + ,` | Focus next / previous monitor |
| `SUPER + SHIFT + .` / `SUPER + SHIFT + ,` | Send window to next / previous monitor |

## Workspaces
| Keys | Action |
|---|---|
| `SUPER + 1 … 9, 0` | Go to workspace 1 … 10 |
| `SUPER + SHIFT + 1 … 9, 0` | Send window to workspace 1 … 10 |
| `SUPER + D` | **Overview of all workspaces**: grid with live window previews. Click a window to focus it, click a workspace to go there, drag a window onto another workspace to move it, middle-click to close it, type to search, arrows/Tab + Enter, Esc. Again to close |
| `SUPER + ALT + → / L` or `SUPER + Page Down` | Next workspace |
| `SUPER + ALT + ← / H` or `SUPER + Page Up` | Previous workspace |
| `SUPER + ALT + SHIFT + → / L` | Take the window to the next workspace |
| `SUPER + ALT + SHIFT + ← / H` | Take the window to the previous workspace |
| `SUPER + Tab` | Last used workspace (back and forth) |
| `SUPER + scroll` | Next / previous workspace |
| `SUPER + S` | Show / hide scratchpad |
| `SUPER + SHIFT + A` | Send window to scratchpad |
| 3-finger swipe left/right | Switch workspace |

## Media (also work on the lock screen)
Volume up/down/mute, mic mute, brightness up/down, play/pause/next/previous keys.

## Waybar (mouse)
| Where | Click | Other |
|---|---|---|
| `󰣇 NS` logo | launcher | right-click: keybinds |
| workspaces | — (see troubleshooting) | scroll: switch workspace. Each shows its number + an icon per open app |
| containers | lazydocker | hidden while Docker is stopped |
| cpu / memory | btop | |
| network | nmtui (Wi-Fi) | |
| volume | mixer (pavucontrol) | right-click: mute · scroll: volume |
| brightness | | scroll: brightness |
| bell | notification center | right-click: do not disturb |
| ⏻ | power menu | |

## tmux (prefix: `Ctrl + a`, `Ctrl + b` also works)
| Keys | Action |
|---|---|
| `prefix |` or `prefix \` | Split left/right (same directory) |
| `prefix -` | Split top/bottom |
| `prefix h / j / k / l` | Move between panes |
| `prefix H / J / K / L` | Resize pane (repeatable) |
| `prefix c` | New window (same directory) |
| `prefix 1 … 9` | Go to window |
| `prefix Tab` | Last window |
| `prefix x` | Close pane |
| `prefix S` | New / attach session by name |
| `prefix z` | Zoom pane |
| `prefix [` | Copy mode (`v` select, `y` copy to clipboard) |
| `prefix r` | Reload tmux config |
| `prefix d` | Detach |

## Neovim (LazyVim, leader = `Space`)
Press `Space` and wait: which-key shows every command. The ones you'll use most —
**every control, plus how to add keymaps / plugins / language servers: [neovim.md](neovim.md)**.

| Keys | Action |
|---|---|
| `Space Space` / `Space f f` | Find file |
| `Space /` / `Space f w` | Grep in project |
| `Space ,` | Switch buffer |
| `Space e` | File tree |
| `Space g g` | lazygit |
| `] h` / `[ h` | Next / previous git change |
| `Space g p` | Preview git change |
| `g d` / `g r` / `K` | Go to definition / references / hover docs |
| `Space c a` | Code action |
| `Space c r` | Rename symbol |
| `Space c f` | Format |
| `] d` / `[ d` | Next / previous diagnostic |
| `Space x x` | Diagnostics list |
| `Space d b` / `Space d c` | Debugger: breakpoint / continue |
| `Space y` | Yank to system clipboard |

## Shell (zsh)
| Keys | Action |
|---|---|
| `Ctrl + R` | Fuzzy search history (fzf) |
| `Ctrl + T` | Fuzzy pick a file into the command line |
| `Alt + C` | Fuzzy cd into a directory |
| `↑ / ↓` | History search for what you already typed |
| `→` (end of line) | Accept the grey autosuggestion |
