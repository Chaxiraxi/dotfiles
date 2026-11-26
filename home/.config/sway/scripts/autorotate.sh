#!/usr/bin/env bash
# Rotation automatique de l'écran interne via iio-sensor-proxy.
# Comme GNOME, la rotation n'est appliquée qu'en mode tablette et si le
# verrou de rotation est désactivé. Le tactile et le stylet suivent
# automatiquement (map_to_output).
#
# Usage : autorotate.sh [daemon]   surveille l'accéléromètre
#         autorotate.sh apply      applique la dernière orientation connue

state="$XDG_RUNTIME_DIR/sway-tablet/$(basename "${SWAYSOCK:-default}" .sock)"
scripts="$HOME/.config/sway/scripts"
laptop="eDP-1"
mkdir -p "$state"

# Orientation de l'accéléromètre → transformation Sway
# (inverser 90 et 270 ici si l'écran tourne dans le mauvais sens)
transform_for() {
    case "$1" in
        normal)    echo normal ;;
        bottom-up) echo 180 ;;
        right-up)  echo 90 ;;
        left-up)   echo 270 ;;
        *)         echo "" ;;
    esac
}

apply() {
    [ "$(cat "$state/mode" 2>/dev/null)" = tablet ] || return 0
    "$scripts/rotation-lock.sh" locked && return 0

    orientation=$(cat "$state/orientation" 2>/dev/null)
    transform=$(transform_for "$orientation")
    [ -n "$transform" ] || return 0
    [ "$(cat "$state/transform" 2>/dev/null)" = "$transform" ] && return 0

    swaymsg -q output "$laptop" transform "$transform"
    echo "$transform" > "$state/transform"
    "$scripts/touch-gestures.sh" restart
}

daemon() {
    # Une seule instance (le script est relancé à chaque démarrage de sway)
    exec 9>"$state/autorotate.lock"
    flock -n 9 || exit 0

    stdbuf -oL monitor-sensor --accel | while IFS= read -r line; do
        case "$line" in
            *"orientation changed:"*)
                orientation=${line##*: }
                ;;
            *"Has accelerometer (orientation: "*)
                orientation=${line#*orientation: }
                orientation=${orientation%%,*}
                ;;
            *)
                continue
                ;;
        esac
        echo "$orientation" > "$state/orientation"
        apply
    done
}

case "${1:-daemon}" in
    daemon) daemon ;;
    apply)  apply ;;
esac
