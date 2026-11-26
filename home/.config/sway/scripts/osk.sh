#!/usr/bin/env bash
# Contrôle du clavier virtuel (squeekboard, actif en mode tablette).
# Il apparaît seul quand un champ de texte est sélectionné ; ce script
# permet de le forcer (glissement depuis le bas de l'écran).
# Usage : osk.sh show|hide|toggle

call() {
    busctl --user call sm.puri.OSK0 /sm/puri/OSK0 sm.puri.OSK0 SetVisible b "$1"
}

case "$1" in
    show) call true ;;
    hide) call false ;;
    toggle)
        if busctl --user get-property sm.puri.OSK0 /sm/puri/OSK0 sm.puri.OSK0 Visible \
            | grep -q true; then
            call false
        else
            call true
        fi
        ;;
esac
