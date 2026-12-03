#!/usr/bin/env bash
# Contrôle du clavier virtuel (squeekboard).
# En mode tablette, il apparaît seul quand un champ de texte est
# sélectionné ; ce script permet de le forcer (glissement depuis le bas,
# bouton du dock, réglages rapides), y compris en mode portable.
# Usage : osk.sh show|hide|toggle|visible

call() {
    busctl --user call sm.puri.OSK0 /sm/puri/OSK0 sm.puri.OSK0 SetVisible b "$1"
}

is_visible() {
    busctl --user get-property sm.puri.OSK0 /sm/puri/OSK0 sm.puri.OSK0 Visible \
        2>/dev/null | grep -q true
}

# Lance squeekboard s'il ne tourne pas (mode portable) et attend son service
ensure_running() {
    busctl --user status sm.puri.OSK0 >/dev/null 2>&1 && return
    pgrep -x squeekboard >/dev/null || setsid -f squeekboard >/dev/null 2>&1
    for _ in $(seq 50); do
        busctl --user status sm.puri.OSK0 >/dev/null 2>&1 && return
        sleep 0.1
    done
}

case "$1" in
    show)
        ensure_running
        call true
        ;;
    hide)
        is_visible && call false
        ;;
    toggle)
        if is_visible; then
            call false
        else
            ensure_running
            call true
        fi
        ;;
    visible)
        is_visible && echo true || echo false
        ;;
    *)
        sed -n '2,6p' "$0" | sed -E 's/^# ?//'
        exit 1
        ;;
esac
exit 0
