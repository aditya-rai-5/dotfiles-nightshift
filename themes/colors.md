# NIGHTSHIFT palette

| Name | Hex | Used for |
|---|---|---|
| BACKGROUND | `#080B12` | window, terminal, bar background |
| BACKGROUND_SECONDARY | `#101522` | popups, tooltips, inputs, tmux status |
| SURFACE | `#151B29` | selected rows, hover, inactive borders |
| PRIMARY_PURPLE | `#A855F7` | active workspace, focus border, keywords, git branch |
| NEON_GREEN | `#39FF14` | cursor, logo, system status, prompt ❯, success |
| CYAN | `#00E5FF` | clock, info modules, paths, functions |
| TEXT | `#D8DEE9` | normal text |
| MUTED | `#8491A5` | comments, inactive text |
| BORDER | `#6D28D9` | window/popup borders, selection |
| ERROR | `#FF4D6D` | errors, power button, failed command |
| WARNING | `#FACC15` | warnings, git changes |

Derived shades (kept close to the palette): `#5EF38C` soft green for code strings in Neovim,
`#C084FC` light purple, `#3B4561` line numbers / bright black, `#5B7CFF` terminal blue.

## Where each app defines its colors
Change a color by search-and-replace of its hex value in these files:

| App | File |
|---|---|
| Hyprland borders, glow | `hypr/hyprland.lua` (table `C` at the top) |
| Lock screen | `hypr/hyprlock.conf` (variables at the top) |
| Waybar | `waybar/style.css` (`@define-color` at the top) |
| Notifications | `swaync/style.css` |
| Launcher / menus | `rofi/config.rasi` (`*` block) |
| Terminal | `kitty/kitty.conf` (colors section) |
| tmux | `tmux/tmux.conf` (look section) |
| Prompt | `starship/starship.toml` (`[palettes.nightshift]`) |
| Shell highlighting, fzf | `zsh/.zshrc` |
| Neovim | `nvim/lua/plugins/colorscheme.lua` (table `P`) |
| GTK apps | `gtk/gtk.css` |
| lazygit, yazi | `lazygit/config.yml`, `yazi/theme.toml` |
| Wallpaper | `themes/wallpaper/generate.py` (top of file) |

One-shot recolor example (purple → pink everywhere):

    cd ~/dotfiles-nightshift
    grep -rIli 'a855f7' --exclude-dir=.git . | xargs sed -i 's/a855f7/ec4899/Ig'
