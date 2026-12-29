#!/usr/bin/env bash
# ⚡ Thor screenshots
#
#   screenshot.sh region clipboard|file   pick with the lightning overlay
#   screenshot.sh output clipboard|file   whole monitor
#   (save is used by the overlay itself)

MODE="${1:-region}"
TARGET="${2:-clipboard}"
HYPR="$HOME/.config/hypr"
SHOTS="$HOME/Pictures/Screenshots"
OVERLAY="$HYPR/quickshell/storm_shot"

sound() { pw-play --volume "${2:-1}" "$HYPR/sounds/$1.wav" >/dev/null 2>&1 & }

# Crop the frozen frame: save <target> <WxH+X+Y> <frame>
save() {
    local target="$1" geometry="$2" frame="$3" file
    sound thunder_strike 0.6
    if [ "$target" = "clipboard" ]; then
        file="$(mktemp --suffix=.png)"
    else
        mkdir -p "$SHOTS"
        file="$SHOTS/Screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"
    fi
    if magick "$frame" -crop "$geometry" +repage -define png:compression-level=4 "$file"; then
        wl-copy --type image/png < "$file"
        if [ "$target" = "clipboard" ]; then
            notify-send -a "Thor Hyprland" -i "$file" "⚡ Lightning Captured" "Copied to the clipboard"
            (sleep 10; rm -f -- "$file") & # the notification still shows it as a thumbnail
        else
            notify-send -a "Thor Hyprland" -i "$file" "⚡ Lightning Captured" "Saved as ${file##*/} and copied"
        fi
    else
        notify-send -u critical -a "Thor Hyprland" "Screenshot failed" "Could not save the image"
        [ "$target" = "clipboard" ] && rm -f -- "$file"
    fi
    rm -f -- "$frame"
}

hyprshot_capture() {
    if [ "$TARGET" = "clipboard" ]; then
        hyprshot -m "$MODE" --clipboard-only
    else
        mkdir -p "$SHOTS"
        hyprshot -m "$MODE" -o "$SHOTS"
    fi
    sound electric_snap
}

region() {
    exec 9>"${XDG_RUNTIME_DIR:-/tmp}/thor_storm_shot.lock"
    flock -n 9 || exit 0 # already open

    local monitor frame
    monitor="$(hyprctl monitors -j | jq -c '.[] | select(.focused)')"
    # Uncompressed and in memory, so the screen freezes right away
    frame="$(mktemp --tmpdir="${XDG_RUNTIME_DIR:-/tmp}" storm_shot.XXXXXX.ppm)"
    grim -t ppm -o "$(jq -r .name <<< "$monitor")" "$frame" || { rm -f -- "$frame"; exit 1; }

    export STORM_FRAME="$frame" STORM_TARGET="$TARGET" STORM_SCRIPT="$HYPR/scripts/screenshot.sh"
    STORM_SCREEN="$(jq -r .name <<< "$monitor")"
    STORM_WINDOWS="$(hyprctl clients -j | jq -c --argjson m "$monitor" '
        [ .[] | select(.mapped and (.hidden | not) and .monitor == $m.id
            and (.workspace.id == $m.activeWorkspace.id or (.workspace.id == $m.specialWorkspace.id and .workspace.id != 0))) ]
        | sort_by([.workspace.id >= 0, (.floating | not), .focusHistoryID])
        | map([.at[0] - $m.x, .at[1] - $m.y, .size[0], .size[1]])')"
    export STORM_SCREEN STORM_WINDOWS
    if ! quickshell -p "$OVERLAY" 9>&- >/dev/null 2>&1; then
        rm -f -- "$frame"
        hyprshot_capture
    fi
}

case "$MODE" in
    save) save "$2" "$3" "$4" ;;
    region) if command -v quickshell >/dev/null && [ -d "$OVERLAY" ]; then region; else hyprshot_capture; fi ;;
    *) hyprshot_capture ;;
esac
