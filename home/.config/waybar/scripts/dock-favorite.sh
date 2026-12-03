#!/usr/bin/env bash
# Favoris du dock (mode tablette).
#   status <id>  état pour Waybar : point sous l'icône si l'appli est
#                ouverte, surbrillance si elle a le focus
#   click <id>   lance l'appli, ou affiche sa fenêtre si elle est ouverte
#                (appuis suivants : fenêtre suivante de la même appli)
#   watch        met à jour les favoris à chaque changement de fenêtre
# <id> : identifiant .desktop (kitty, org.gnome.Nautilus…)
# Usage : dock-favorite.sh status|click <id> · dock-favorite.sh watch

dock_pattern="^waybar -c .*/waybar/dock\.jsonc"
signal=9

# Noms possibles des fenêtres de l'appli (minuscules) : identifiant .desktop
# et StartupWMClass éventuel (fenêtres XWayland, ex. « Chatgpt »)
window_names() {
    local id=$1 dir file class=""
    IFS=: read -ra dirs <<< "${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
    for dir in "${dirs[@]}"; do
        file="$dir/applications/$id.desktop"
        if [ -f "$file" ]; then
            class=$(grep -m1 '^StartupWMClass=' "$file" | cut -d= -f2-)
            break
        fi
    done
    printf '%s\n%s\n' "${id,,}" "${class,,}" | grep -v '^$' | jq -R . | jq -sc .
}

# Fenêtres de l'appli : id<TAB>focus<TAB>masquée (scratchpad)
windows() {
    swaymsg -t get_tree -r | jq -r --argjson names "$(window_names "$1")" '
        .nodes[] as $output | $output.nodes[] as $ws
        | $ws | recurse(.nodes[]?, .floating_nodes[]?)
        | select(.pid? and (.type == "con" or .type == "floating_con"))
        | select((.app_id // .window_properties.class // "" | ascii_downcase) as $n
                 | $names | index($n))
        | "\(.id)\t\(.focused)\t\($ws.name == "__i3_scratch")"'
}

case "$1" in
    status)
        list=$(windows "$2")
        if [ -z "$list" ]; then
            echo '{"text": "•", "class": "idle"}'
        elif grep -q $'\ttrue\t' <<< "$list"; then
            echo '{"text": "•", "class": ["running", "focused"]}'
        else
            echo '{"text": "•", "class": "running"}'
        fi
        ;;
    click)
        mapfile -t list < <(windows "$2")
        if [ ${#list[@]} -eq 0 ]; then
            setsid -f gtk-launch "$2" >/dev/null 2>&1
            exit 0
        fi
        # Fenêtre à afficher : la suivante si l'appli a déjà le focus
        target=0
        for i in "${!list[@]}"; do
            if [ "$(cut -f2 <<< "${list[$i]}")" = true ]; then
                target=$(( (i + 1) % ${#list[@]} ))
                break
            fi
        done
        IFS=$'\t' read -r id _ hidden <<< "${list[$target]}"
        if [ "$hidden" = true ]; then
            swaymsg -q "[con_id=$id] scratchpad show"
        else
            swaymsg -q "[con_id=$id] focus"
        fi
        ;;
    watch)
        # Waybar arrête ce processus avec le dock
        swaymsg -m -t subscribe '["window"]' |
        jq --unbuffered -r 'select(.change | test("new|close|focus|move")) | .change' |
        while read -r _; do
            pkill -RTMIN+$signal -f "$dock_pattern"
        done
        ;;
    *)
        sed -n '2,10p' "$0" | sed -E 's/^# ?//'
        exit 1
        ;;
esac
