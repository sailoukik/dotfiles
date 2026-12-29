#!/usr/bin/env bash
# Open today's saga, or close it if it is already open
CARD="$HOME/.config/hypr/quickshell/saga"
quickshell kill -p "$CARD" >/dev/null 2>&1 || exec quickshell -p "$CARD" >/dev/null 2>&1
