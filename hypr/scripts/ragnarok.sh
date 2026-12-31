#!/usr/bin/env bash
# ᚺ Ragnarok alerts - borders pulse red on low battery or an overheating CPU
#
#   ragnarok.sh watch   monitor in the background (started from autostart.lua)
#   ragnarok.sh test    show the pulse once, then restore the borders
#
# Pulses when an alert starts and once a minute after that. In between, the
# border stays solid red until the battery is charging or the CPU cools down.

HYPR="$HOME/.config/hypr"
RUN="${XDG_RUNTIME_DIR:-/tmp}"

BATTERY_LOW="${RAGNAROK_BATTERY_LOW:-15}"  # percent, while discharging
TEMP_HOT="${RAGNAROK_TEMP_HOT:-95}"        # C, must hold for HOT_POLLS checks
TEMP_COOL="${RAGNAROK_TEMP_COOL:-88}"      # C, alert clears below this
HOT_POLLS=3
POLL="${RAGNAROK_POLL:-5}"                 # seconds between checks
REPEAT=60                                  # seconds between pulses

RED="0xFFFF5555"
EMBER="0xFF4A0E0E"

find_supply() {
    local d
    for d in /sys/class/power_supply/BAT*; do
        [ -r "$d/capacity" ] && { echo "$d"; return; }
    done
}

find_cpu_temp() {
    local z
    for z in /sys/class/thermal/thermal_zone*; do
        [ "$(cat "$z/type" 2>/dev/null)" = "x86_pkg_temp" ] && { echo "$z/temp"; return; }
    done
}

border() {
    hyprctl eval "thor_alert = true; hl.config({ general = { col = { active_border = { colors = { '$1', '$2' }, angle = 45 } } } })" >/dev/null 2>&1
}

pulse() {
    local i
    "$HYPR/scripts/thor_keys.py" alert # keyboard breathes red until restore
    for i in 1 2 3 4; do
        border "$RED" "$RED"; sleep 0.45
        border "$EMBER" "$RED"; sleep 0.45
    done
    border "$RED" "$RED"
}

# Reapplying the power mode also puts the Thor border colors back
restore() { "$HYPR/scripts/thor_keys.py" calm; hyprctl eval "thor_alert = false" >/dev/null 2>&1; "$HYPR/scripts/power_mode.sh" reapply; }

battery_alert() {
    local capacity status
    [ -n "$BATTERY" ] || return 1
    read -r capacity < "$BATTERY/capacity"
    read -r status < "$BATTERY/status"
    [ "$status" = "Discharging" ] && [ "$capacity" -le "$BATTERY_LOW" ]
}

HOT=0
HOT_COUNT=0
heat_alert() {
    local temp
    [ -n "$CPU_TEMP" ] && read -r temp < "$CPU_TEMP" || return 1
    temp=$((temp / 1000))
    if [ "$temp" -ge "$TEMP_HOT" ]; then
        HOT_COUNT=$((HOT_COUNT + 1))
        [ "$HOT_COUNT" -ge "$HOT_POLLS" ] && HOT=1
    else
        HOT_COUNT=0
        [ "$temp" -lt "$TEMP_COOL" ] && HOT=0
    fi
    [ "$HOT" = 1 ]
}

watch() {
    exec 9>"$RUN/thor_ragnarok.lock"
    flock -n 9 || exit 0

    local reasons="" now last_pulse=0
    while true; do
        now=""
        battery_alert && now+="battery "
        heat_alert && now+="heat "

        if [ -z "$now" ]; then
            [ -n "$reasons" ] && restore
        else
            [ -z "$reasons" ] && "$HOME/.config/hypr/scripts/feats.py" note ragnarok 9>&-
            [[ "$now" == *battery* && "$reasons" != *battery* ]] &&
                notify-send -u critical -a "Thor Hyprland" "ᚺ Ragnarok Nears" "Battery is at $(cat "$BATTERY/capacity")%. Plug in soon." -i battery-caution
            [[ "$now" == *heat* && "$reasons" != *heat* ]] &&
                notify-send -u critical -a "Thor Hyprland" "ᚲ Muspelheim Burns" "CPU is holding above ${TEMP_HOT}°C" -i dialog-warning
            if [ "$now" != "$reasons" ] || [ $((SECONDS - last_pulse)) -ge "$REPEAT" ]; then
                pulse
                last_pulse=$SECONDS
            else
                border "$RED" "$RED" # a reload or mode switch may have reset it
            fi
        fi
        reasons="$now"
        sleep "$POLL" 9>&-
    done
}

BATTERY="${RAGNAROK_BATTERY:-$(find_supply)}"
CPU_TEMP="${RAGNAROK_CPU_TEMP:-$(find_cpu_temp)}"

case "${1:-}" in
    watch) watch ;;
    test) pulse; sleep 1; restore ;;
    *) echo "usage: ${0##*/} watch|test" >&2; exit 2 ;;
esac
