#!/usr/bin/env bash
# Bouton multimédia pour Waybar (n'importe quel lecteur MPRIS : Spotify, Brave…).
# Visible seulement quand un média est en lecture ou en pause.
# Réagit immédiatement aux changements (playerctl --follow) et revérifie
# l'état toutes les 2 s, au cas où un lecteur disparaît sans prévenir.
# Usage : media-button.sh prev|toggle|next

icon_prev=$'\uf048'
icon_next=$'\uf051'
icon_play=$'\uf04b'
icon_pause=$'\uf04c'

last=""

emit() {
    local status text out
    status=$(playerctl status 2>/dev/null)
    case "$status" in
        Playing|Paused)
            case "$1" in
                prev) text=$icon_prev ;;
                next) text=$icon_next ;;
                toggle)
                    if [ "$status" = Playing ]; then text=$icon_pause; else text=$icon_play; fi
                    ;;
            esac
            out=$(printf '{"text": "%s", "class": "%s"}' "$text" "${status,,}")
            ;;
        *)
            out='{"text": ""}'
            ;;
    esac
    if [ "$out" != "$last" ]; then
        echo "$out"
        last=$out
    fi
}

exec 3< <(playerctl --follow status 2>/dev/null)

emit "$1"
while :; do
    read -r -t 2 -u 3 _
    rc=$?
    # Flux playerctl terminé (EOF) : on continue en simple vérification périodique
    if [ "$rc" -ne 0 ] && [ "$rc" -le 128 ]; then
        sleep 2
    fi
    emit "$1"
done
