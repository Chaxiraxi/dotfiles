#!/usr/bin/env bash
# Applique un fond d'écran avec transition animée (awww).
# Usage : wallpaper.sh [image]
# Sans argument, réapplique le dernier fond choisi (ou celui par défaut).

default="$HOME/Images/Wallpapers/spacewar.png"
state="${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper"

if [ -n "$1" ]; then
  img="${1/#\~/$HOME}"
else
  img="$(cat "$state" 2>/dev/null)"
  [ -f "$img" ] || img="$default"
fi

if ! awww query >/dev/null 2>&1; then
  # Ouverture de session : on part d'un écran noir (sans restaurer le cache)
  # pour que la transition vers le fond d'écran soit visible.
  awww-daemon --no-cache >/dev/null 2>&1 &
  for _ in $(seq 50); do
    awww query >/dev/null 2>&1 && break
    sleep 0.1
  done
  awww clear 000000
  # sleep 0.25
fi

awww img "$img" \
  --resize crop \
  --transition-type grow \
  --transition-pos 0.5,0.5 \
  --transition-duration 1.2 \
  --transition-fps 120 &&
  mkdir -p "${state%/*}" &&
  realpath "$img" >"$state"
