#!/usr/bin/env bash
# Mjolnir lock screen, with hyprlock as the safety net
#
#   lock.sh          lock with the hammer strike sound
#   lock.sh quiet    lock silently (used when idle or before sleep)

HYPR="$HOME/.config/hypr"
LOCK="$HYPR/quickshell/mjolnir_lock"
RUN="${XDG_RUNTIME_DIR:-/tmp}"

exec 9>"$RUN/thor_lock.lock"
flock -n 9 || exit 0 # already locked

if command -v quickshell >/dev/null && [ -f "$LOCK/shell.qml" ]; then
    [ "$1" = "quiet" ] && export THOR_LOCK_QUIET=1
    THOR_LOCK_IMAGE="$(cat "$RUN/thor_wallpaper" 2>/dev/null)"
    [ -f "$THOR_LOCK_IMAGE" ] || THOR_LOCK_IMAGE="$HYPR/wallpapers/thor_wallpaper.jpg"
    export THOR_LOCK_IMAGE
    QS_DISABLE_CRASH_HANDLER=1 quickshell -p "$LOCK" >/dev/null 2>&1 9>&-
    [ $? -eq 42 ] && exit 0 # unlocked with the right password
fi

# Anything else, even a crash, leaves the session locked for hyprlock to take over
hyprlock -c "$HYPR/hyprlock.conf"
