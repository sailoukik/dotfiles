#!/usr/bin/env bash
# Open a Thor overlay from quickshell/, or close it if it is already open.
# Overlays only run while they are on screen.
#
#   overlay.sh saga|feats|overview|runes|power

VIEW="$HOME/.config/hypr/quickshell/$1"
[ -f "$VIEW/shell.qml" ] || { echo "No overlay called '$1'" >&2; exit 1; }

exec 9>"${XDG_RUNTIME_DIR:-/tmp}/thor_overlay_$1.lock"
if flock -n 9; then
    quickshell -p "$VIEW" >/dev/null 2>&1 9>&- &
    wait $!
else
    quickshell kill -p "$VIEW" >/dev/null 2>&1
fi
