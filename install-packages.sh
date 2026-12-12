#!/usr/bin/env bash
# Install the NIGHTSHIFT packages (official repos only) and protect them from
# being removed as "orphans" later. Run it yourself: it asks for your sudo password.
#
#   ./install-packages.sh          install missing + mark all as explicit
#   ./install-packages.sh --check  only list what is missing
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"

mapfile -t PKGS < <(sed -E 's/#.*//; s/[[:space:]]+$//' "$DIR/packages.txt" | grep -v '^[[:space:]]*$')

missing=()
for p in "${PKGS[@]}"; do pacman -Qq "$p" &>/dev/null || missing+=("$p"); done

if [[ "${1:-}" == "--check" ]]; then
    if ((${#missing[@]})); then printf 'missing (%d): %s\n' "${#missing[@]}" "${missing[*]}"; exit 1; fi
    echo "all ${#PKGS[@]} packages installed"; exit 0
fi

[[ -f /etc/arch-release ]] || { echo "Not Arch Linux; stopping."; exit 1; }

if ((${#missing[@]})); then
    echo ":: Missing (${#missing[@]}): ${missing[*]}"
    # -Syu in the same transaction: installing from a newer database without
    # upgrading is a partial upgrade, which Arch does not support.
    sudo pacman -Syu --needed "${missing[@]}"
else
    echo ":: All ${#PKGS[@]} packages already installed"
fi

echo ":: Marking all NIGHTSHIFT packages as explicitly installed"
# rust may be provided by rustup; only mark names that are really installed
installed=()
for p in "${PKGS[@]}"; do pacman -Qq "$p" &>/dev/null && installed+=("$(pacman -Qq "$p")"); done
sudo pacman -D --asexplicit "${installed[@]}" >/dev/null

echo ":: Rust toolchain"
if command -v rustup >/dev/null; then
    rustup default &>/dev/null || rustup default stable
    # rustup's rust-analyzer stub comes first on PATH and needs this component
    grep -q '^rust-analyzer' <<<"$(rustup component list --installed 2>/dev/null)" || rustup component add rust-analyzer
fi

cat <<'MSG'

Done. Next:
  chsh -s /usr/bin/zsh            # zsh as your login shell (asks your password)
  ~/dotfiles-nightshift/install.sh  # link the configs (if not done yet)
  then log out and log back in.
MSG
