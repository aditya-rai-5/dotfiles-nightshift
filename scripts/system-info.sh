#!/usr/bin/env bash
# System snapshot as a notification (SUPER+I). Cheap: reads /proc and /sys, runs nothing heavy.
# Docker is only asked if its daemon is already running (it is socket-activated, and
# calling `docker ps` would start it).
set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"
up=$(uptime -p 2>/dev/null | sed 's/^up //')
load=$(cut -d' ' -f1-3 /proc/loadavg)
mem=$(free -h | awk '/^Mem:/ {print $3 " / " $2}')
swap=$(free -h | awk '/^Swap:/ {print $3 " / " $2}')
disk=$(df -h / | awk 'NR==2 {print $3 " / " $2 " (" $5 ")"}')
bat=$(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -1)
batst=$(cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -1)
temp=""
for z in /sys/class/thermal/thermal_zone*; do
    [[ "$(cat "$z/type" 2>/dev/null)" == x86_pkg_temp ]] && temp="$(( $(cat "$z/temp") / 1000 ))°C"
done
ip=$(ip -4 -o route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i=="src") print $(i+1)}')
if systemctl is-active --quiet docker.service; then
    dk="$(docker ps -q 2>/dev/null | wc -l) running"
else
    dk="daemon stopped"
fi
body=$(cat <<TXT
<b>host</b>     $(cat /proc/sys/kernel/hostname) · $(uname -r)
<b>uptime</b>   $up
<b>load</b>     $load${temp:+ · $temp}
<b>memory</b>   $mem  (swap $swap)
<b>disk /</b>   $disk
<b>battery</b>  ${bat:-n/a}% ${batst:-}
<b>network</b>  ${ip:-offline}
<b>docker</b>   $dk
TXT
)
notify "NIGHTSHIFT // system" "$body"
