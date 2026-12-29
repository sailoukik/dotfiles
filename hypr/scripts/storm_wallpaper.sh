#!/usr/bin/env bash
# ᛞ Storm wallpapers - the Thor sky follows the time of day
#
#   storm_wallpaper.sh watch                 change through the day (autostart.lua)
#   storm_wallpaper.sh dawn|day|dusk|night   show one now, until the next phase
#   storm_wallpaper.sh now                   go back to the current phase
#
# A wallpaper picked elsewhere (such as Brain_Shell) is left alone until the
# next login or "now".

WALLS="$HOME/.config/hypr/wallpapers"
RUN="${XDG_RUNTIME_DIR:-/tmp}"

# Hour each phase starts
DAWN=5
DAY=8
DUSK=17
NIGHT=20

phase() {
    local hour="${STORM_HOUR:-$(date +%-H)}"
    if   [ "$hour" -ge "$NIGHT" ] || [ "$hour" -lt "$DAWN" ]; then echo night
    elif [ "$hour" -ge "$DUSK" ]; then echo dusk
    elif [ "$hour" -ge "$DAY" ]; then echo day
    else echo dawn
    fi
}

image() {
    if [ "$1" = day ]; then echo "$WALLS/thor_wallpaper.jpg"; else echo "$WALLS/thor_$1.jpg"; fi
}

# Tells Brain_Shell which picture to add depth to (LivingWallpaper.qml)
tell() { [ "$(cat "$RUN/thor_wallpaper" 2>/dev/null)" = "$1" ] || echo "$1" > "$RUN/thor_wallpaper"; }

# Sweep in from the top right, where the lightning starts
show() {
    tell "$(image "$1")"
    swww img "$(image "$1")" --transition-type grow --transition-pos 0.85,1.0 \
        --transition-duration 2 --transition-fps 60
}

# True while the wallpaper on screen is one of ours
is_ours() { swww query 2>/dev/null | grep -qE '/hypr/wallpapers/thor_(wallpaper|dawn|dusk|night)\.jpg'; }

watch() {
    exec 9>"$RUN/thor_storm_wallpaper.lock"
    flock -n 9 || exit 0

    local last now try
    for try in {1..50}; do # wait for swww-daemon at login
        swww query >/dev/null 2>&1 && break
        sleep 0.2 9>&-
    done
    last="$(phase)"
    show "$last"
    while sleep "${STORM_POLL:-60}" 9>&-; do
        is_ours || tell none
        now="$(phase)"
        [ "$now" = "$last" ] && continue
        last="$now"
        is_ours && show "$now"
    done
}

case "${1:-}" in
    watch) watch ;;
    now) show "$(phase)" ;;
    dawn|day|dusk|night) show "$1" ;;
    *) echo "usage: ${0##*/} watch|now|dawn|day|dusk|night" >&2; exit 2 ;;
esac
