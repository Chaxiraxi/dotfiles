#!/usr/bin/env bash
# Ouvre une application, ou la ferme si elle est déjà ouverte : un second
# appui sur le module Waybar referme la fenêtre (pratique au doigt).
# Usage : toggle-app.sh <app_id> <commande…>

app_id=$1
shift

if swaymsg -t get_tree -r | jq -e --arg id "$app_id" \
    'any(.. | objects | select(.pid? and .app_id? == $id); true)' >/dev/null; then
    swaymsg -q "[app_id=\"^${app_id//./\\.}\$\"] kill"
else
    exec "$@"
fi
