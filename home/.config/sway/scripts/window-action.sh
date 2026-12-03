#!/usr/bin/env bash
# Actions sur la fenêtre active, pensées pour le tactile (dock du mode
# tablette, menu « Envoyer vers… »).
#
# Usage : window-action.sh close        fermer la fenêtre
#         window-action.sh float        flottant ⇄ mosaïque
#         window-action.sh fullscreen   plein écran
#         window-action.sh minimize     envoyer au scratchpad
#         window-action.sh send N|new   envoyer vers l'espace N / un espace vide
#         window-action.sh menu         ouvrir le menu « Envoyer vers… »
#         window-action.sh list         entrées du menu (pour Elephant)

focused_id() {
    swaymsg -t get_tree -r | jq -r '
        [recurse(.nodes[]?, .floating_nodes[]?)
         | select(.focused and (.type == "con" or .type == "floating_con"))
         | .id][0] // empty'
}

no_window() {
    notify-send -a "Fenêtres" -i dialog-information-symbolic -t 2000 \
        "Aucune fenêtre sélectionnée" "Touche d'abord la fenêtre à déplacer."
}

# Premier numéro d'espace libre (1 à 10)
free_workspace() {
    swaymsg -t get_workspaces -r | jq -r '
        [.[].num] as $used
        | [range(1; 11) | select(. as $n | $used | index($n) | not)][0] // empty'
}

case "$1" in
    close)      swaymsg -q kill ;;
    float)      swaymsg -q floating toggle ;;
    fullscreen) swaymsg -q fullscreen toggle ;;
    minimize)   swaymsg -q move scratchpad ;;
    send)
        [ -n "$(focused_id)" ] || { no_window; exit 0; }
        target=$2
        if [ "$target" = new ]; then
            target=$(free_workspace)
            [ -n "$target" ] || exit 0
        fi
        swaymsg -q move container to workspace number "$target"
        ;;
    menu)
        [ -n "$(focused_id)" ] || { no_window; exit 0; }
        walker -m menus:window
        ;;
    list)
        # Une ligne par entrée : valeur<TAB>texte<TAB>sous-texte<TAB>icône
        current=$(swaymsg -t get_workspaces -r | jq '[.[] | select(.focused) | .num][0] // 0')
        swaymsg -t get_tree -r | jq -r --argjson current "$current" '
            def apps: [recurse(.nodes[]?, .floating_nodes[]?)
                       | select(.pid? and (.type == "con" or .type == "floating_con"))
                       | (.app_id // .window_properties.class // "?" | split(".") | last)]
                      | unique | join(", ");
            [recurse(.nodes[]?) | select(.type == "workspace" and .num >= 1)] as $ws
            | (range(1; 11) as $n
               | select($n != $current)
               | ([$ws[] | select(.num == $n)][0]) as $w
               | "\($n)\tEspace \($n)\t\(if $w then ($w | apps | if . == "" then "vide" else . end) else "vide" end)\tgo-jump-symbolic"),
              "new\tNouvel espace vide\tPremier espace libre\tlist-add-symbolic"'
        ;;
    *)
        sed -n '2,12p' "$0" | sed -E 's/^# ?//'
        exit 1
        ;;
esac
