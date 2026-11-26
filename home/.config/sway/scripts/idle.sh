#!/usr/bin/env bash
# Gestion de l'inactivité (reprise des réglages GNOME) :
#   4 min 30 : écran assombri
#   5 min    : verrouillage
#   5 min 30 : écran éteint
#   10 min   : mise en veille (sur batterie uniquement)

scripts="$HOME/.config/sway/scripts"

exec swayidle -w \
    timeout 270 "$scripts/dim.sh on" resume "$scripts/dim.sh off" \
    timeout 300 'loginctl lock-session' \
    timeout 330 'swaymsg "output * power off"' resume 'swaymsg "output * power on"' \
    timeout 600 '[ "$(cat /sys/class/power_supply/ADP1/online)" = 0 ] && systemctl suspend' \
    before-sleep 'loginctl lock-session; sleep 0.5' \
    lock 'pgrep -x swaylock >/dev/null || swaylock -f' \
    unlock 'pkill -USR1 -x swaylock'
