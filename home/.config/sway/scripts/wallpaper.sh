#!/usr/bin/env bash
# Applique un fond d'écran avec transition animée (awww).
# Usage : wallpaper.sh [image]   applique l'image sur tous les écrans
#         wallpaper.sh watch     applique le fond aux écrans branchés ensuite
# Sans argument, réapplique le dernier fond choisi (ou celui par défaut).

default="$HOME/Images/Wallpapers/spacewar.png"
state="${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper"

current_image() {
  local img
  img="$(cat "$state" 2>/dev/null)"
  [ -f "$img" ] || img="$default"
  echo "$img"
}

# Écrans sans image (awww les remplit d'une couleur unie à leur apparition)
outputs_without_image() {
  awww query 2>/dev/null | sed -n 's/^[^:]*: \([^:]*\): .*currently displaying: color.*/\1/p' | paste -sd,
}

apply() {
  awww img "$@" \
    --resize crop \
    --transition-type grow \
    --transition-pos 0.5,0.5 \
    --transition-duration 1.2 \
    --transition-fps 120
}

watch() {
  # Une seule instance (le script est relancé à chaque rechargement de sway)
  local lock="${XDG_RUNTIME_DIR:-/tmp}/wallpaper-watch.lock" outputs
  exec 9>"$lock"
  flock -n 9 || exit 0

  swaymsg -t subscribe -m '["output"]' 2>/dev/null | while read -r _; do
    # Laisse à awww le temps de prendre en compte le nouvel écran
    sleep 0.5
    outputs=$(outputs_without_image)
    [ -n "$outputs" ] && apply -o "$outputs" "$(current_image)"
  done
}

if [ "$1" = watch ]; then
  watch
  exit
fi

if [ -n "$1" ]; then
  img="${1/#\~/$HOME}"
else
  img="$(current_image)"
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

apply "$img" &&
  mkdir -p "${state%/*}" &&
  realpath "$img" >"$state"
