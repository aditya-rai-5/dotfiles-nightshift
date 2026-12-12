#!/usr/bin/env bash
# waybar module: number of running Docker containers.
# Prints nothing (module hidden) when Docker is not running — it never starts the daemon.
command -v docker >/dev/null 2>&1 || exit 0
systemctl is-active --quiet docker.service || exit 0
names=$(timeout 3 docker ps --format '{{.Names}}' 2>/dev/null) || exit 0
n=$(printf '%s' "$names" | grep -c .)
((n == 0)) && { printf '{"text":"󰡨 0","tooltip":"Docker running, no containers","class":"idle"}\n'; exit 0; }
tip=$(printf '%s' "$names" | sed 's/"/\\"/g' | paste -sd'|' | sed 's/|/\\n/g')
printf '{"text":"󰡨 %s","tooltip":"%s","class":"active"}\n' "$n" "$tip"
