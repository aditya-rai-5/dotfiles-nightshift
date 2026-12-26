# Firewall (opt-in)

Arch ships with no active firewall. On shared networks (cafés, conferences) every
listening dev server or database is reachable by others on the LAN. NIGHTSHIFT provides an
`nftables` ruleset, **never applied automatically**.

## Policy (`system/nftables.conf`)

* accept established/related, loopback, ICMP and ICMPv6, DHCPv6 replies
* **drop everything else incoming**; outgoing is unrestricted
* mDNS (UDP 5353) is a commented line, enable it if you need `.local` discovery

The file only replaces its own `inet nightshift` table and never flushes the ruleset, so
Docker's tables survive.

## Install

    system/install-firewall.sh --check    # validate only
    system/install-firewall.sh            # installs to /etc/nftables.conf, enables the service
    system/install-firewall.sh --remove   # undo, restores your previous /etc/nftables.conf

An existing `/etc/nftables.conf` is backed up to `/etc/nftables.conf.pre-nightshift`.

## Verify

    sudo nft list ruleset                 # shows table inet nightshift
    ss -tlnp                              # your listeners
    nmap -Pn -p- <laptop-ip>              # from another machine: nothing open

## Docker caveat

Published ports (`-p 8080:80`) are NAT-ed by Docker and go through the forward path, so
**the input chain does not protect them**. Bind dev containers to loopback:

    docker run -p 127.0.0.1:8080:80 ...

In compose: `ports: ["127.0.0.1:8080:80"]`.

## Troubleshooting

* Something local stopped working: check `sudo nft list ruleset`, then temporarily
  `sudo systemctl stop nftables`.
* Incoming service wanted (e.g. SSH): add `tcp dport 22 accept` to the input chain and re-run the installer.
