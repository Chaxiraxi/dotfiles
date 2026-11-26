#!/usr/bin/env bash
# Espace de travail précédent / suivant, façon GNOME :
# on peut toujours aller un cran après le dernier espace occupé (nouvel
# espace vide), mais pas au-delà d'un espace vide.
# Usage : workspace-step.sh next|prev

current=$(swaymsg -t get_workspaces -r | jq -r '.[] | select(.focused) | .num')
[ -z "$current" ] || [ "$current" -lt 1 ] && current=1

case "$1" in
    next)
        empty=$(swaymsg -t get_tree -r | jq -r --argjson n "$current" '
            [recurse(.nodes[]?, .floating_nodes[]?)
             | select(.type == "workspace" and .num == $n)
             | ((.nodes | length) + (.floating_nodes | length))][0] // 0')
        [ "$empty" -eq 0 ] && exit 0
        [ "$current" -ge 10 ] && exit 0
        swaymsg -q workspace number $((current + 1))
        ;;
    prev)
        [ "$current" -le 1 ] && exit 0
        swaymsg -q workspace number $((current - 1))
        ;;
esac
