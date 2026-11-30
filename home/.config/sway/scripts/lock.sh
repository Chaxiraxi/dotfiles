#!/usr/bin/env bash
# Verrouille avec hyprlock. hyprlock ne sait flouter que tout le fond : on
# prépare donc ici la zone de l'encadré, plus floutée, affichée sous la carte.
# Taille de la zone = taille de la carte dans hyprlock.conf (700x900, pixels physiques).

output="eDP-1"
card="/run/user/$(id -u)/hyprlock-card.png"

pgrep -x hyprlock >/dev/null && exit 0

rm -f "$card"
grim -t ppm -o "$output" - 2>/dev/null \
    | magick - -gravity center -crop 700x900+0+0 +repage \
        -scale 10% -blur 0x2.5 -resize '700x900!' \
        -modulate 95,117 -brightness-contrast 0x-15 \
        -attenuate 0.25 +noise Uniform \
        "$card" 2>/dev/null

exec hyprlock "$@"
