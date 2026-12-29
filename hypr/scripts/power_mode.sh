#!/usr/bin/env bash
# ᛟ Thor power modes
#   thor    full effects (on AC)
#   odin    Odin's Sleep: calmer effects (on battery)
#   worthy  Worthy Mode: no effects, performance profile (games, compiling)
#
#   power_mode.sh watch    follow the charger (started from autostart.lua)
#   power_mode.sh toggle   switch thor/odin by hand until the charger next changes
#   power_mode.sh worthy   enter or leave Worthy Mode
#   power_mode.sh reapply  restore the current mode after a config reload
#   power_mode.sh odin|thor|status

HYPR="$HOME/.config/hypr"
RUN="${XDG_RUNTIME_DIR:-/tmp}"
STATE="$RUN/thor_power_mode"
PREV_PROFILE="$RUN/thor_prev_profile"
FAN="${THOR_FAN_CONTROL:-$HOME/.local/src/Brain_Shell/src/scripts/FanControl.sh}"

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
    # Start from the real config so the full-power values live in one place
    hyprctl eval "thor_mode = '$1'
        dofile('$HYPR/modules/look_and_feel.lua')
        hl.config({ animations = { enabled = true } })
        $(grep 'leaf = "borderangle"' "$HYPR/modules/animations.lua")
        if thor_realm_apply then thor_realm_apply() end" >/dev/null

    case "$1" in
        odin)
            hyprctl eval 'hl.config({ decoration = { blur = { passes = 1 }, shadow = { enabled = false } } })
                hl.animation({ leaf = "borderangle", enabled = false })' >/dev/null ;;
        worthy)
            hyprctl eval 'hl.config({
                general = { gaps_in = 0, gaps_out = 0 },
                decoration = { rounding = 0, inactive_opacity = 1.0, dim_inactive = false,
                    blur = { enabled = false }, shadow = { enabled = false } },
                animations = { enabled = false } })' >/dev/null ;;
    esac
    echo "$1" > "$STATE"
}

# Same helper as the fan button, so it may ask for a password
enter_worthy() {
    [ -x "$FAN" ] || [ -f "$FAN" ] || return 0
    bash "$FAN" status > "$PREV_PROFILE"
    bash "$FAN" set max
}

leave_worthy() {
    [ -s "$PREV_PROFILE" ] && [ -f "$FAN" ] || return 0
    [ "$(bash "$FAN" status)" = "$(cat "$PREV_PROFILE")" ] || bash "$FAN" set "$(cat "$PREV_PROFILE")"
    rm -f "$PREV_PROFILE"
}

announce() {
    if [ "$1" = "worthy" ]; then
        pw-play "$HYPR/sounds/mjolnir_strike.wav" >/dev/null 2>&1 &
        notify-send -a "Thor Hyprland" "ᛏ You Are Worthy" "Effects off, full performance" -i input-gaming
    elif [ "$1" = "odin" ]; then
        notify-send -a "Thor Hyprland" "ᛟ Odin's Sleep" "The storm rests to save power" -i battery
    else
        pw-play "$HYPR/sounds/thunder_strike.wav" >/dev/null 2>&1 &
        "$HYPR/scripts/thunder_flash.sh"
        notify-send -a "Thor Hyprland" "ᚦ The Storm Awakens" "Full power restored" -i ac-adapter
    fi
}

switch() {
    local from
    from="$(current_mode)"
    apply "$1"
    # The metal window frames only notice a full reload
    if [ "$1" = "worthy" ] || [ "$from" = "worthy" ]; then hyprctl reload >/dev/null; fi
    announce "$1"
    if [ "$1" = "worthy" ] && [ "$from" != "worthy" ]; then enter_worthy; fi
    if [ "$from" = "worthy" ] && [ "$1" != "worthy" ]; then leave_worthy; fi
}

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
            # Worthy Mode stays on until it is switched off by hand
            case "$(current_mode)" in "$now"|worthy) continue ;; esac
            switch "$now" 9>&-
        fi
    done < <(udevadm monitor --udev --subsystem-match=power_supply 9>&-)
}

case "${1:-status}" in
    watch) watch ;;
    toggle) if [ "$(current_mode)" = "odin" ]; then switch thor; else switch odin; fi ;;
    worthy) if [ "$(current_mode)" = "worthy" ]; then switch "$(wanted_mode)"; else switch worthy; fi ;;
    reapply) apply "$(current_mode)" ;;
    odin|thor) switch "$1" ;;
    status) current_mode ;;
    *) echo "usage: ${0##*/} watch|toggle|worthy|reapply|odin|thor|status" >&2; exit 2 ;;
esac
