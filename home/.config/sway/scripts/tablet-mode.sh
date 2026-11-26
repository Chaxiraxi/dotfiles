#!/usr/bin/env bash
# Bascule mode portable ⇄ mode tablette (appelé par bindswitch tablet:on/off).
# Usage : tablet-mode.sh on|off

state="$XDG_RUNTIME_DIR/sway-tablet/$(basename "${SWAYSOCK:-default}" .sock)"
scripts="$HOME/.config/sway/scripts"
laptop="eDP-1"
mkdir -p "$state"

start_dock() {
    pgrep -x nwg-dock >/dev/null && return
    nwg-dock -p bottom -o "$laptop" -x -i 48 -mb 10 -nows \
        -c "walker" -lp start -hd 0 >/dev/null 2>&1 &
    disown
}

case "$1" in
    on)
        echo tablet > "$state/mode"
        swaymsg -q input type:touchpad events disabled
        gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true
        if ! pgrep -x squeekboard >/dev/null; then
            squeekboard >/dev/null 2>&1 &
            disown
        fi
        start_dock
        "$scripts/autorotate.sh" apply
        "$scripts/touch-gestures.sh" restart
        ;;
    off)
        echo laptop > "$state/mode"
        swaymsg -q input type:touchpad events enabled
        gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled false
        pkill -x squeekboard
        pkill -x nwg-dock
        "$scripts/touch-gestures.sh" stop
        swaymsg -q output "$laptop" transform normal
        echo normal > "$state/transform"
        ;;
    *)
        echo "Usage : $0 on|off" >&2
        exit 1
        ;;
esac

# Met à jour l'indicateur de verrou de rotation dans Waybar
pkill -RTMIN+8 waybar
exit 0
