#!/usr/bin/env bash
# Captures d'écran façon GNOME.
#   region : sélection d'une zone puis annotation avec satty
#   screen : écran courant → fichier + presse-papiers
#   window : fenêtre active → fichier + presse-papiers

dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Images")/Captures d’écran"
mkdir -p "$dir"
file="$dir/Capture d’écran du $(date +'%Y-%m-%d %H-%M-%S').png"

notify() {
    notify-send -a "Capture d’écran" -i "$file" "Capture d’écran enregistrée" \
        "Copiée dans le presse-papiers"
}

case "$1" in
    region)
        geom=$(slurp -d -b 1e1e2e66 -c cba6f7ff -s cba6f722 -w 2) || exit 0
        grim -g "$geom" - | satty --filename - --output-filename "$file"
        ;;
    screen)
        output=$(swaymsg -t get_outputs -r | jq -r '.[] | select(.focused) | .name')
        grim -o "$output" "$file" && wl-copy < "$file" && notify
        ;;
    window)
        geom=$(swaymsg -t get_tree -r | jq -r '
            recurse(.nodes[]?, .floating_nodes[]?) | select(.focused)
            | .rect | "\(.x),\(.y) \(.width)x\(.height)"')
        grim -g "$geom" "$file" && wl-copy < "$file" && notify
        ;;
    *)
        echo "Usage : $0 region|screen|window" >&2
        exit 1
        ;;
esac
