# Installation

NIGHTSHIFT is installed in four steps. None of them reboots, logs out, or touches `/etc`.

## 1. Packages (official repos only, asks for your password)

    ~/dotfiles-nightshift/install-packages.sh          # or: --check to only list what's missing

* Installs whatever in `packages.txt` is missing, with a full `-Syu` in the same transaction
  (installing from a newer database without upgrading = partial upgrade, unsupported on Arch).
* Marks every package in the list as **explicitly installed**. On 2026-12-12 a
  `pacman -Rns` of end-4 also removed Hyprland, NetworkManager, openssh and more, because
  they were only installed as end-4 dependencies. This makes that impossible for these packages.
* No AUR packages.

## 2. Login shell

    chsh -s /usr/bin/zsh

Takes effect at your next login. Bash stays installed and `~/.bashrc` is untouched.

## 3. Link the configs

    ~/dotfiles-nightshift/install.sh --dry-run    # see what would change
    ~/dotfiles-nightshift/install.sh

What it does:

| Step | Detail |
|---|---|
| checks | Arch, Hyprland ≥ 0.56 (Lua config), missing packages |
| retire old links | removes `~/.config/{mako,fuzzel,foot}` only if they are links into `~/Project/dotfiles` |
| link | each config dir/file in this repo → its place under `~/.config` (or `~/.zshrc`) |
| keep old files | anything already at a target is moved to `~/.local/state/nightshift/replaced/<time>/` |
| manifest | `~/.local/state/nightshift/manifest` lists every link, for `uninstall.sh` |
| validate | Hyprland `--verify-config`, waybar/swaync JSON, TOML files, tmux, zsh, kitty, rofi, all scripts |

Re-running it is safe: links that are already right are left alone, and no empty backup
folders are made.

## 4. Log out and back in
Hyprland's autostart (bar, notifications, wallpaper, idle, clipboard, polkit, keyring) only
runs at login.

## Neovim first start
Open `nvim` once with internet: lazy.nvim installs LazyVim and plugins, Mason installs the few
tools pacman doesn't have (codelldb, debugpy adapter, gomodifytags, impl, linters). Then
`:checkhealth`.

## GitHub CLI (for open-source work)

    gh auth login          # choose SSH, use your existing ~/.ssh/id_ed25519
    clone-fork owner/repo  # fork + clone + "upstream" remote (zsh function)
    gsync                  # rebase your branch on upstream's default branch
