#!/usr/bin/env bash
# Mode tablette : une appli visible par espace, en onglets tactiles.
#   on    passe les espaces en onglets (titres plus grands) et surveille les
#         nouveaux espaces ; les dispositions d'origine sont mémorisées
#   off   restaure les dispositions et la taille des titres
#   restyle réapplique la taille des titres (après un rechargement de Sway)
#   watch (interne) passe en onglets chaque nouvel espace qui reçoit sa
#         première fenêtre
# Usage : tablet-tabs.sh on|off|restyle

state="$XDG_RUNTIME_DIR/sway-tablet/$(basename "${SWAYSOCK:-default}" .sock)"
saved="$state/tabbed-workspaces"
mkdir -p "$state"

# Titres (et donc onglets) : mode tablette / mode portable (10-theme.conf)
font_tablet="pango:Adwaita Sans 13"
padding_tablet="16 12"
font_laptop="pango:Adwaita Sans 10"
padding_laptop="12 6"

# Conteneur « effectif » d'un espace : on descend tant qu'il n'y a qu'un
# seul conteneur enfant (Sway en crée lors des changements de disposition).
JQ_TARGET='def target: if (.nodes | length) == 1 and (.nodes[0].nodes | length) > 0
                       then .nodes[0] | target else . end;'

# Espaces à passer en onglets : nom<TAB>disposition d'origine<TAB>id
# L'id est celui d'un enfant du conteneur effectif (« layout » agit sur le
# parent ; sous un espace, Sway regroupe les fenêtres dans un conteneur à
# onglets). Les espaces déjà en onglets ou en pile sont ignorés.
split_workspaces() {
    swaymsg -t get_tree -r | jq -r "$JQ_TARGET"'
        recurse(.nodes[]?) | select(.type == "workspace" and .name != "__i3_scratch")
        | select(.nodes | length > 0)
        | .name as $name | target
        | select(.layout == "splith" or .layout == "splitv")
        | "\($name)\t\(.layout)\t\(.nodes[0].id)"'
}

# Passe un espace en onglets en mémorisant sa disposition d'origine
make_tabbed() { # nom disposition id
    swaymsg -q "[con_id=$3] layout tabbed" || return
    grep -q "^$1	" "$saved" 2>/dev/null || printf '%s\t%s\n' "$1" "$2" >> "$saved"
}

watch() {
    exec 9>"$state/tabs-watch.lock"
    flock -n 9 || exit 0
    swaymsg -m -t subscribe '["window"]' | jq --unbuffered -r 'select(.change == "new") | .container.id' |
    while read -r id; do
        # Nouvelle fenêtre seule sur un espace en mosaïque → onglets
        swaymsg -t get_tree -r | jq -r --argjson id "$id" '
            recurse(.nodes[]?) | select(.type == "workspace")
            | select(.layout == "splith" or .layout == "splitv")
            | select((.nodes | length) == 1 and .nodes[0].id == $id)
            | "\(.name)\t\(.layout)\t\($id)"' |
        while IFS=$'\t' read -r name layout cid; do
            make_tabbed "$name" "$layout" "$cid"
        done
    done
}

case "$1" in
    on)
        swaymsg -q font "$font_tablet"
        swaymsg -q titlebar_padding "$padding_tablet"
        split_workspaces | while IFS=$'\t' read -r name layout id; do
            make_tabbed "$name" "$layout" "$id"
        done
        if ! pgrep -f "tablet-tabs.sh watch" >/dev/null; then
            setsid -f "$0" watch >/dev/null 2>&1
        fi
        ;;
    off)
        pkill -f "tablet-tabs.sh watch"
        swaymsg -q font "$font_laptop"
        swaymsg -q titlebar_padding "$padding_laptop"
        [ -f "$saved" ] || exit 0
        # Espaces encore en onglets : disposition d'origine
        tree=$(swaymsg -t get_tree -r)
        while IFS=$'\t' read -r name layout; do
            id=$(jq -r --arg n "$name" "$JQ_TARGET"'
                [recurse(.nodes[]?) | select(.type == "workspace" and .name == $n)
                 | target | select(.layout == "tabbed") | .nodes[0].id // empty][0]
                // empty' <<< "$tree")
            [ -n "$id" ] && swaymsg -q "[con_id=$id] layout $layout"
        done < "$saved"
        rm -f "$saved"
        ;;
    restyle)
        swaymsg -q font "$font_tablet"
        swaymsg -q titlebar_padding "$padding_tablet"
        ;;
    watch)
        watch
        ;;
    *)
        echo "Usage : $0 on|off|restyle" >&2
        exit 1
        ;;
esac
