#!/usr/bin/env bash
# Hands the power key to the Mjolnir power menu for as long as this Hyprland runs.
# Without it (login screen, or if this stops) the key shuts down as usual, and
# holding it for several seconds always forces the laptop off.

[ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] || exit 1
PID="$(head -n 1 "$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/hyprland.lock")"
[ -n "$PID" ] || exit 1

exec 9>"$XDG_RUNTIME_DIR/thor_power_key.lock"
flock -n 9 || exit 0

exec systemd-inhibit --what=handle-power-key --mode=block --who="Thor Hyprland" \
    --why="The power key opens the Mjolnir menu" tail -s 5 --pid="$PID" -f /dev/null
