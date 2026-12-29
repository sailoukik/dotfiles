#!/usr/bin/env bash
# ⚒ Uru Forge borders - build and load zacoons' imgborders plugin
#
#   uru_borders.sh build   compile it for the installed Hyprland (after updates)
#   uru_borders.sh load    load it if a matching build exists (autostart.lua)
#
# Each build is named after the Hyprland commit it was made for, so an outdated
# plugin is never loaded after an update.

REPO="https://codeberg.org/zacoons/imgborders.git"
SHARE="${XDG_DATA_HOME:-$HOME/.local/share}/thor"
SRC="$SHARE/imgborders"

commit() { hyprctl version -j | jq -r .commit; }

build() {
    local hypr pin
    hypr="$(commit)"
    mkdir -p "$SHARE"
    if [ -d "$SRC/.git" ]; then git -C "$SRC" fetch -q origin; else git clone -q "$REPO" "$SRC"; fi || return 1
    # The plugin lists which of its commits suits each Hyprland release
    pin="$(git -C "$SRC" show origin/HEAD:hyprpm.toml | grep -F "\"$hypr\"" | grep -oE '[0-9a-f]{40}' | tail -1)"
    if [ -z "$pin" ] || [ "$pin" = "$hypr" ]; then
        echo "imgborders does not support this Hyprland version yet ($hypr)" >&2
        return 1
    fi
    git -C "$SRC" checkout -q "$pin" && rm -rf "${SRC:?}/build" &&
        cmake -S "$SRC" -B "$SRC/build" -DCMAKE_BUILD_TYPE=Release >/dev/null &&
        cmake --build "$SRC/build" -j4 >/dev/null &&
        install -m755 "$SRC/build/libimgborders.so" "$SHARE/imgborders-$hypr.so" &&
        echo "Built. It loads at the next login."
}

load() {
    local plugin
    plugin="$SHARE/imgborders-$(commit).so"
    [ -f "$plugin" ] || exit 0
    hyprctl plugin list | grep -q imgborders && exit 0
    hyprctl plugin load "$plugin" && hyprctl reload
}

case "${1:-}" in
    build) build ;;
    load) load ;;
    *) echo "usage: ${0##*/} build|load" >&2; exit 2 ;;
esac
