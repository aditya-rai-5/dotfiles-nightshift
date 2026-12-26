#!/usr/bin/env bash
# Opt-in: install and enable the NIGHTSHIFT nftables ruleset. Needs sudo.
#
#   system/install-firewall.sh            check, install to /etc/nftables.conf, enable
#   system/install-firewall.sh --check    only validate the ruleset, change nothing
#   system/install-firewall.sh --remove   disable the service, restore the backup
set -euo pipefail

SRC="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)/nftables.conf"
DEST=/etc/nftables.conf
BAK=/etc/nftables.conf.pre-nightshift

command -v nft >/dev/null || { echo "nft not found: sudo pacman -S nftables" >&2; exit 1; }

case "${1:-}" in
--check)
    sudo nft -c -f "$SRC" && echo "ruleset OK"
    ;;
--remove)
    sudo systemctl disable --now nftables.service
    sudo nft delete table inet nightshift 2>/dev/null || true
    if [[ -f $BAK ]]; then sudo mv -f "$BAK" "$DEST"; echo "restored $DEST"; fi
    echo "firewall removed"
    ;;
"")
    sudo nft -c -f "$SRC"
    if [[ -f $DEST ]] && ! cmp -s "$SRC" "$DEST" && [[ ! -f $BAK ]]; then
        sudo cp -a "$DEST" "$BAK"; echo "backed up $DEST to $BAK"
    fi
    sudo install -m 644 "$SRC" "$DEST"
    sudo systemctl enable nftables.service
    sudo systemctl restart nftables.service
    echo "firewall active. Verify: sudo nft list ruleset"
    ;;
*)
    echo "usage: $0 [--check|--remove]" >&2; exit 2
    ;;
esac
