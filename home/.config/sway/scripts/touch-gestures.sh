#!/usr/bin/env bash
# Gestes tactiles sur l'écran (lisgd), actifs en mode tablette :
#   1 doigt, bas → haut depuis le bord bas      : clavier virtuel
#   1 doigt, haut → bas depuis le bord haut     : centre de notifications
#   1 doigt, depuis le bord gauche / droit      : espace précédent / suivant
#   2 doigts, bas → haut depuis le bord bas     : lanceur
#   3 doigts, haut → bas                        : fermer la fenêtre
# Usage : touch-gestures.sh start|stop|restart

state="$XDG_RUNTIME_DIR/sway-tablet/$(basename "${SWAYSOCK:-default}" .sock)"
scripts="$HOME/.config/sway/scripts"

touch_device() {
    for dev in /sys/class/input/event*; do
        if [ "$(cat "$dev/device/name" 2>/dev/null)" = "Wacom HID 53B7 Finger" ]; then
            echo "/dev/input/${dev##*/}"
            return
        fi
    done
}

# Transformation de l'écran → nombre de quarts de tour pour lisgd
orientation() {
    case "$(cat "$state/transform" 2>/dev/null)" in
        90)  echo 1 ;;
        180) echo 2 ;;
        270) echo 3 ;;
        *)   echo 0 ;;
    esac
}

start() {
    dev=$(touch_device)
    [ -n "$dev" ] || { echo "Écran tactile introuvable" >&2; exit 1; }
    lisgd -d "$dev" -o "$(orientation)" -t 150 -s 1.5 \
        -g "1,DU,B,*,R,$scripts/osk.sh show" \
        -g "1,UD,T,*,R,swaync-client -op -sw" \
        -g "1,LR,L,*,R,$scripts/workspace-step.sh prev" \
        -g "1,RL,R,*,R,$scripts/workspace-step.sh next" \
        -g "2,DU,B,*,R,walker" \
        -g "3,UD,*,*,R,swaymsg kill" \
        >/dev/null 2>&1 &
    disown
}

stop() {
    pkill -x lisgd
}

case "$1" in
    start)   pgrep -x lisgd >/dev/null || start ;;
    stop)    stop ;;
    restart) stop; sleep 0.2; start ;;
esac
