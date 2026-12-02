#!/usr/bin/env bash
# Mode d'affichage de l'écran externe : normal (étendu), miroir ou présentation.
# Usage : display-mode.sh normal              arrête le miroir / la présentation
#         display-mode.sh mirror [écran] [fit|cover|exact]
#         display-mode.sh present [écran]     miroir pilotable avec wl-present
#         display-mode.sh full|window|region|freeze|scaling|output
#                                             pilote la présentation (la démarre si besoin)
#         display-mode.sh current             affiche le mode actuel
#         display-mode.sh watch               sortie JSON continue pour Waybar

laptop="eDP-1"
export WL_PRESENT_DMENU='walker --dmenu'
# Tube de commande de wl-present (sans pipectl, il utilise son propre « shim »)
present_pipe="${XDG_RUNTIME_DIR:-/tmp}/pipectl.$(id -u).wl-present.pipe"

# Premier écran actif autre que le portable (ou celui passé en argument)
external() {
    if [ -n "$1" ]; then echo "$1"; return; fi
    swaymsg -t get_outputs | jq -r --arg l "$laptop" \
        'first(.[] | select(.active and .name != $l) | .name) // empty'
}

current() {
    if pgrep -x wl-present >/dev/null; then echo present
    elif pgrep -x wl-mirror >/dev/null; then echo mirror
    else echo normal
    fi
}

stop() {
    pkill -x wl-present
    pkill -x wl-mirror
    # wl-present tué ne supprime pas son tube, et refuse ensuite de redémarrer
    rm -f "$present_pipe"
}

start() {
    local mode=$1 out
    out=$(external "$2")
    if [ -z "$out" ]; then
        echo "Aucun écran externe actif." >&2
        return 1
    fi
    stop
    case "$mode" in
        mirror)  setsid -f wl-mirror --fullscreen-output "$out" --scaling "${3:-fit}" "$laptop" &>/dev/null ;;
        present) setsid -f wl-present mirror "$laptop" --fullscreen-output "$out" &>/dev/null ;;
    esac
    echo "$out"
}

# Envoie une commande à wl-present, en lançant la présentation si elle ne tourne pas
present_cmd() {
    if [ "$(current)" != present ]; then
        start present >/dev/null || return 1
        # Laisse à wl-present le temps de créer son tube de commande
        for _ in $(seq 20); do
            [ -p "$present_pipe" ] && break
            sleep 0.1
        done
    fi
    wl-present "$@"
}

# Clic sur une fenêtre visible → sa zone au format slurp
pick_window() {
    swaymsg -t get_tree \
        | jq -r '.. | select(.pid? and .visible?) | .rect | "\(.x),\(.y) \(.width)x\(.height)"' \
        | slurp
}

watch() {
    local last="" out mode text tooltip json
    exec 3< <(swaymsg -t subscribe -m '["output"]' 2>/dev/null)
    while :; do
        out=$(external)
        mode=$(current)
        # Fenêtre de présentation fermée à la main : wl-present reste orphelin
        # (délai de 3 s pour ne pas couper une présentation en train de démarrer)
        if [ "$mode" = present ] && ! pgrep -x wl-mirror >/dev/null \
            && [ "$(ps -o etimes= -p "$(pgrep -xo wl-present)")" -ge 3 ]; then
            stop
            mode=normal
        fi
        if [ -z "$out" ]; then
            # Écran débranché : on n'abandonne pas une fenêtre miroir sur le portable
            [ "$mode" != normal ] && stop
            json='{"text": "", "class": "hidden"}'
        else
            case "$mode" in
                mirror)  text="󰍺"; tooltip="Miroir" ;;
                present) text="󰐯"; tooltip="Présentation" ;;
                *)       text="󰍹"; tooltip="Étendu" ;;
            esac
            json=$(jq -cn --arg t "$text" --arg c "$mode" \
                --arg tt "$out · $tooltip"$'\nClic : kanshi-editor\nClic droit : changer de mode' \
                '{text: $t, class: $c, tooltip: $tt}')
        fi
        if [ "$json" != "$last" ]; then
            echo "$json"
            last=$json
        fi
        # Réagit aux branchements immédiatement, et au mode toutes les secondes
        read -r -t 1 -u 3 _
        rc=$?
        if [ "$rc" -ne 0 ] && [ "$rc" -le 128 ]; then
            sleep 1
        fi
    done
}

case "$1" in
    normal)  stop ;;
    mirror)  start mirror "$2" "$3" ;;
    present) start present "$2" ;;
    full)    present_cmd unset-region ;;
    window)  region=$(pick_window) && present_cmd set-region "$region" ;;
    region)  present_cmd set-region ;;
    freeze)  present_cmd toggle-freeze ;;
    scaling) present_cmd set-scaling ${2:+"$2"} ;;
    output)  present_cmd set-output ${2:+"$2"} ;;
    current) current ;;
    watch)   watch ;;
    *)
        echo "Usage : ${0##*/} normal|mirror|present|full|window|region|freeze|scaling|output|current|watch" >&2
        exit 2
        ;;
esac
