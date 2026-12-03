#!/usr/bin/env bash
# Bascule mode portable ⇄ mode tablette.
# Appelé par bindswitch tablet:on/off (écran replié à 180°) et par le bouton
# « Tablette » des réglages rapides (SwayNC).
#
#   on      clavier virtuel, dock, onglets tactiles, gestes de bord, rotation
#           auto, pavé tactile coupé
#   off     retour au mode portable (écran en orientation normale)
#   reapply réapplique les réglages du mode tablette après un rechargement
#           de Sway (pavé tactile, titres…) ; sans effet en mode portable
#   status  affiche « true » en mode tablette, « false » sinon
# Usage : tablet-mode.sh on|off|reapply|status

state="$XDG_RUNTIME_DIR/sway-tablet/$(basename "${SWAYSOCK:-default}" .sock)"
scripts="$HOME/.config/sway/scripts"
laptop="eDP-1"
dock_config="$HOME/.config/waybar/dock.jsonc"
dock_style="$HOME/.config/waybar/dock.css"
mkdir -p "$state"

previous=$(cat "$state/mode" 2>/dev/null)

start_dock() {
    pgrep -f "^waybar -c $dock_config" >/dev/null && return
    setsid -f waybar -c "$dock_config" -s "$dock_style" >/dev/null 2>&1
}

stop_dock() {
    pkill -f "^waybar -c $dock_config"
}

case "$1" in
    on)
        echo tablet > "$state/mode"
        swaymsg -q input type:touchpad events disabled
        # Toucher une appli du dock affiche sa fenêtre, même sur un autre espace
        swaymsg -q focus_on_window_activation focus
        gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true
        if ! pgrep -x squeekboard >/dev/null; then
            setsid -f squeekboard >/dev/null 2>&1
        fi
        start_dock
        "$scripts/tablet-tabs.sh" on
        "$scripts/autorotate.sh" apply
        "$scripts/touch-gestures.sh" restart
        ;;
    off)
        echo laptop > "$state/mode"
        swaymsg -q input type:touchpad events enabled
        swaymsg -q focus_on_window_activation smart
        gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled false
        pkill -x squeekboard
        stop_dock
        "$scripts/touch-gestures.sh" stop
        swaymsg -q output "$laptop" transform normal
        echo normal > "$state/transform"
        # Le rechargement de Sway rappelle « off » : ne restaure les onglets
        # qu'en sortant réellement du mode tablette
        [ "$previous" = tablet ] && "$scripts/tablet-tabs.sh" off
        ;;
    reapply)
        [ "$previous" = tablet ] || exit 0
        swaymsg -q input type:touchpad events disabled
        swaymsg -q focus_on_window_activation focus
        "$scripts/tablet-tabs.sh" restyle
        exit 0
        ;;
    status)
        [ "$previous" = tablet ] && echo true || echo false
        exit 0
        ;;
    *)
        sed -n '2,12p' "$0" | sed -E 's/^# ?//'
        exit 1
        ;;
esac

# Met à jour l'indicateur de verrou de rotation dans Waybar
pkill -RTMIN+8 waybar
exit 0
