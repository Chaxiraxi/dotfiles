#!/usr/bin/env bash
# Applique un fond d'écran avec transition animée (awww).
# Usage : wallpaper.sh [image]

img="${1:-$HOME/Images/Wallpapers/evening-sky.png}"
img="${img/#\~/$HOME}"

if ! awww query >/dev/null 2>&1; then
    awww-daemon >/dev/null 2>&1 &
    for _ in $(seq 50); do
        awww query >/dev/null 2>&1 && break
        sleep 0.1
    done
fi

awww img "$img" \
    --resize crop \
    --transition-type grow \
    --transition-pos 0.5,0.5 \
    --transition-duration 1.2 \
    --transition-fps 120
