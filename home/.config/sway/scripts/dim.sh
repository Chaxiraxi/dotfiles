#!/usr/bin/env bash
# Assombrit l'écran à 30 % de la luminosité actuelle, puis la restaure.
# Usage : dim.sh on|off

case "$1" in
    on)
        cur=$(brightnessctl get)
        brightnessctl -q -s set $((cur * 30 / 100))
        ;;
    off)
        brightnessctl -q -r
        ;;
esac
