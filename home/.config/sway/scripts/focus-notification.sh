#!/usr/bin/env bash
# Clic sur une notification → affiche l'espace et la fenêtre de l'appli
# qui l'a envoyée (même sur un autre espace ou minimisée).
# Lancé par SwayNC (« scripts » → run-on: action), qui fournit :
#   SWAYNC_HINT_SENDER_PID  processus émetteur (si l'appli le transmet)
#   SWAYNC_DESKTOP_ENTRY    identifiant .desktop (si l'appli le transmet)
#   SWAYNC_APP_NAME         nom de l'appli
#
# Recherche de la fenêtre, dans l'ordre :
#   1. processus émetteur ou l'un de ses parents (ex. notify-send lancé
#      dans kitty → kitty)
#   2. identifiant .desktop / StartupWMClass / nom de l'appli

# Laisse l'appli réagir d'abord : si elle s'est déjà affichée, ne rien faire
sleep 0.3

tree=$(swaymsg -t get_tree -r) || exit 0

# Fenêtres : id<TAB>pid<TAB>nom (app_id ou classe X11, en minuscules)<TAB>
#            focus<TAB>masquée (scratchpad)
windows=$(jq -r '
    .nodes[] as $output | $output.nodes[] as $ws
    | $ws | recurse(.nodes[]?, .floating_nodes[]?)
    | select(.pid? and (.type == "con" or .type == "floating_con"))
    | "\(.id)\t\(.pid)\t\(.app_id // .window_properties.class // "" | ascii_downcase)\t\(.focused)\t\($ws.name == "__i3_scratch")"' \
    <<< "$tree")
[ -n "$windows" ] || exit 0

show() { # id masquée
    if [ "$2" = true ]; then
        swaymsg -q "[con_id=$1] scratchpad show"
    else
        swaymsg -q "[con_id=$1] focus"
    fi
    exit 0
}

# Garde les fenêtres retenues ; s'arrête si l'une d'elles a déjà le focus
pick() { # liste de fenêtres
    [ -n "$1" ] || return
    grep -q $'\ttrue\t[a-z]*$' <<< "$1" && exit 0
    IFS=$'\t' read -r id _ _ _ hidden <<< "$(head -n1 <<< "$1")"
    show "$id" "$hidden"
}

# ── 1. Par processus (l'émetteur, puis ses parents) ───────────────────
pid=${SWAYNC_HINT_SENDER_PID//[!0-9]/}
while [ -n "$pid" ] && [ "$pid" -gt 1 ]; do
    pick "$(awk -F'\t' -v p="$pid" '$2 == p' <<< "$windows")"
    pid=$(awk '{print $4}' "/proc/$pid/stat" 2>/dev/null)
done

# ── 2. Par nom ────────────────────────────────────────────────────────
names=()
add_desktop() { # fichier .desktop
    local id class
    id=$(basename "$1" .desktop)
    class=$(grep -m1 '^StartupWMClass=' "$1" | cut -d= -f2-)
    names+=("${id,,}" "${class,,}")
}

IFS=: read -ra dirs <<< "${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
entry=${SWAYNC_DESKTOP_ENTRY%.desktop}
app=$SWAYNC_APP_NAME
[ -n "$entry" ] && names+=("${entry,,}")
[ -n "$app" ] && names+=("${app,,}" "$(tr -d ' ' <<< "${app,,}")")
for dir in "${dirs[@]}"; do
    [ -n "$entry" ] && [ -f "$dir/applications/$entry.desktop" ] &&
        add_desktop "$dir/applications/$entry.desktop"
    # Fichiers .desktop dont le nom (Name=) est celui de l'appli
    if [ -n "$app" ] && [ -d "$dir/applications" ]; then
        while IFS= read -r file; do
            add_desktop "$file"
        done < <(grep -lFx "Name=$app" "$dir"/applications/*.desktop 2>/dev/null)
    fi
done

for name in "${names[@]}"; do
    [ -n "$name" ] || continue
    pick "$(awk -F'\t' -v n="$name" '$3 == n' <<< "$windows")"
done
exit 0
