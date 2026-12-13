#!/usr/bin/env bash
# Call the NIGHTSHIFT Quickshell (quickshell/overview/) over IPC, e.g.
#   qs-ipc.sh media toggle      qs-ipc.sh osd brightness      qs-ipc.sh overview toggle
# If it isn't running, or is running an old copy of the config without that target
# (Quickshell can stop noticing edits when a file is replaced, e.g. by git), it is
# restarted and the call retried, so a click never silently does nothing.
set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"
QS_CFG="$NS/quickshell/overview"
command -v qs >/dev/null 2>&1 || { notify "NIGHTSHIFT" "quickshell is not installed" normal; exit 1; }

call() { out=$(qs -p "$QS_CFG" ipc call "$@" 2>&1); [[ $? -eq 0 && "$out" != *"not found"* && "$out" != *"No running"* ]]; }

call "$@" && exit 0
qs -p "$QS_CFG" kill >/dev/null 2>&1
qs -p "$QS_CFG" --no-duplicate --daemonize >/dev/null 2>&1
for _ in {1..40}; do
    call "$@" && exit 0
    sleep 0.05
done
notify "NIGHTSHIFT" "Quickshell didn't answer: qs log -p $QS_CFG" normal
exit 1
