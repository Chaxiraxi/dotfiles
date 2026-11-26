#!/usr/bin/env bash
# Verrou de rotation (équivalent du bouton GNOME).
# Usage : rotation-lock.sh toggle   bascule le verrou
#         rotation-lock.sh status   sortie JSON pour Waybar (visible en mode tablette)
#         rotation-lock.sh locked   code de retour 0 si verrouillé

state="$XDG_RUNTIME_DIR/sway-tablet/$(basename "${SWAYSOCK:-default}" .sock)"
lock="${XDG_STATE_HOME:-$HOME/.local/state}/sway/rotation-lock"
mkdir -p "$state" "${lock%/*}"

case "$1" in
    toggle)
        if [ -e "$lock" ]; then
            rm -f "$lock"
            swayosd-client --custom-message "Rotation automatique" \
                --custom-icon rotation-allowed-symbolic
            "$HOME/.config/sway/scripts/autorotate.sh" apply
        else
            touch "$lock"
            swayosd-client --custom-message "Rotation verrouillée" \
                --custom-icon rotation-locked-symbolic
        fi
        pkill -RTMIN+8 waybar
        ;;
    locked)
        [ -e "$lock" ]
        ;;
    status)
        if [ "$(cat "$state/mode" 2>/dev/null)" != tablet ]; then
            echo '{"text": "", "class": "hidden"}'
        elif [ -e "$lock" ]; then
            echo '{"text": "󰌾", "tooltip": "Rotation verrouillée", "class": "locked"}'
        else
            echo '{"text": "󰑵", "tooltip": "Rotation automatique", "class": "unlocked"}'
        fi
        ;;
esac
