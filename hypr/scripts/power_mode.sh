#!/usr/bin/env bash
# ᛟ Odin's Sleep - calm the storm on battery, wake it with thunder on AC
#
#   power_mode.sh watch    follow the charger (started from autostart.lua)
#   power_mode.sh toggle   switch by hand until the charger next changes
#   power_mode.sh reapply  restore the current mode after a config reload
#   power_mode.sh odin|thor|status

HYPR="$HOME/.config/hypr"
RUN="${XDG_RUNTIME_DIR:-/tmp}"
STATE="$RUN/thor_power_mode"

on_ac() {
    local supply
    for supply in /sys/class/power_supply/*; do
        [ "$(cat "$supply/type" 2>/dev/null)" = "Mains" ] || continue
        [ "$(cat "$supply/online" 2>/dev/null)" = "1" ] && return 0
    done
    return 1
}

wanted_mode() { if on_ac; then echo thor; else echo odin; fi; }
current_mode() { cat "$STATE" 2>/dev/null || echo thor; }

apply() {
    if [ "$1" = "odin" ]; then
        hyprctl eval 'hl.config({ decoration = { blur = { passes = 1 }, shadow = { enabled = false } } })
            hl.animation({ leaf = "borderangle", enabled = false })' >/dev/null
    else
        # Reuse the real config so the full-power values live in one place
        hyprctl eval "dofile('$HYPR/modules/look_and_feel.lua')" >/dev/null
        hyprctl eval "$(grep 'leaf = "borderangle"' "$HYPR/modules/animations.lua")" >/dev/null
    fi
    echo "$1" > "$STATE"
}

announce() {
    if [ "$1" = "odin" ]; then
        notify-send -a "Thor Hyprland" "ᛟ Odin's Sleep" "The storm rests to save power" -i battery
    else
        pw-play "$HYPR/sounds/thunder_strike.wav" >/dev/null 2>&1 &
        "$HYPR/scripts/thunder_flash.sh"
        notify-send -a "Thor Hyprland" "ᚦ The Storm Awakens" "Full power restored" -i ac-adapter
    fi
}

switch() { apply "$1"; announce "$1"; }

watch() {
    exec 9>"$RUN/thor_power_mode.lock"
    flock -n 9 || exit 0

    local last now
    last="$(wanted_mode)"
    apply "$last"
    while read -r _; do
        now="$(wanted_mode)"
        if [ "$now" != "$last" ]; then
            last="$now"
            [ "$now" = "$(current_mode)" ] || switch "$now" 9>&-
        fi
    done < <(udevadm monitor --udev --subsystem-match=power_supply 9>&-)
}

case "${1:-status}" in
    watch) watch ;;
    toggle) if [ "$(current_mode)" = "odin" ]; then switch thor; else switch odin; fi ;;
    reapply) apply "$(current_mode)" ;;
    odin|thor) switch "$1" ;;
    status) current_mode ;;
    *) echo "usage: ${0##*/} watch|toggle|reapply|odin|thor|status" >&2; exit 2 ;;
esac
