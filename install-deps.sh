#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────────
#  install-deps.sh — installe les dépendances des dotfiles SwayFX
#  (Arch Linux). Ne déploie PAS les dotfiles : voir README.md.
#
#  Usage : ./install-deps.sh [options]
#    --skip-aur      ne pas installer les paquets AUR (ni yay)
#    --skip-extras   ne pas appliquer les réglages annexes
#                    (dossiers Papirus mauves, services, fonds d'écran)
#    -h, --help      afficher cette aide
#
#  Variable d'environnement :
#    SUDO=pkexec ./install-deps.sh   utiliser pkexec au lieu de sudo
# ──────────────────────────────────────────────────────────────────────
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SUDO="${SUDO:-sudo}"
SKIP_AUR=0
SKIP_EXTRAS=0

WALLPAPER_DIR="$HOME/Images/Wallpapers"
WALLPAPER_BASE="https://raw.githubusercontent.com/zhichaoh/catppuccin-wallpapers/main"
WALLPAPERS=(
    landscapes/evening-sky.png
    landscapes/tropic_island_night.jpg
    gradients/magenta_blue.png
    gradients/magenta_pink.png
)

# ── Affichage ─────────────────────────────────────────────────────────
c_mauve=$'\e[38;2;203;166;247m'; c_green=$'\e[38;2;166;227;161m'
c_yellow=$'\e[38;2;249;226;175m'; c_red=$'\e[38;2;243;139;168m'; c_reset=$'\e[0m'
step() { printf '\n%s==>%s %s\n' "$c_mauve" "$c_reset" "$*"; }
ok()   { printf '%s  ✓%s %s\n' "$c_green" "$c_reset" "$*"; }
warn() { printf '%s  !%s %s\n' "$c_yellow" "$c_reset" "$*"; }
die()  { printf '%s  ✗%s %s\n' "$c_red" "$c_reset" "$*" >&2; exit 1; }

usage() { sed -n '3,13p' "$0" | sed -E 's/^# {0,2}//'; exit 0; }

# Lit une liste de paquets en ignorant commentaires et lignes vides
read_list() { grep -vE '^\s*(#|$)' "$1" | awk '{print $1}'; }

# ── Arguments ─────────────────────────────────────────────────────────
for arg in "$@"; do
    case "$arg" in
        --skip-aur)    SKIP_AUR=1 ;;
        --skip-extras) SKIP_EXTRAS=1 ;;
        -h|--help)     usage ;;
        *)             die "Option inconnue : $arg (voir --help)" ;;
    esac
done

# ── Vérifications ─────────────────────────────────────────────────────
[ "$(id -u)" -ne 0 ] || die "Lance ce script en utilisateur normal (pas en root)."
command -v pacman >/dev/null || die "Ce script est prévu pour Arch Linux (pacman introuvable)."
command -v "$SUDO" >/dev/null || die "« $SUDO » introuvable (définis SUDO=pkexec si besoin)."

# ── 1. Paquets des dépôts officiels ───────────────────────────────────
step "Installation des paquets des dépôts officiels"
mapfile -t repo_pkgs < <(read_list "$REPO_DIR/packages/pacman.txt")
"$SUDO" pacman -S --needed "${repo_pkgs[@]}"
ok "${#repo_pkgs[@]} paquets vérifiés"

# ── 2. Paquets AUR ────────────────────────────────────────────────────
if [ "$SKIP_AUR" -eq 0 ]; then
    if ! command -v yay >/dev/null; then
        step "Installation de yay (assistant AUR)"
        "$SUDO" pacman -S --needed base-devel git
        tmp=$(mktemp -d)
        git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
        (cd "$tmp/yay-bin" && makepkg -si)
        rm -rf "$tmp"
        ok "yay installé"
    fi

    step "Installation des paquets AUR"
    if pacman -Qq sway >/dev/null 2>&1 && ! pacman -Qq swayfx >/dev/null 2>&1; then
        warn "« sway » est installé : SwayFX va le remplacer (accepte la suppression quand pacman le demande)."
    fi
    mapfile -t aur_pkgs < <(read_list "$REPO_DIR/packages/aur.txt")
    yay -S --needed --sudo "$SUDO" "${aur_pkgs[@]}"
    ok "${#aur_pkgs[@]} paquets AUR vérifiés"
else
    warn "Paquets AUR ignorés (--skip-aur)"
fi

# ── 3. Réglages annexes ───────────────────────────────────────────────
if [ "$SKIP_EXTRAS" -eq 0 ]; then
    step "Profils d'énergie"
    if busctl --system status net.hadess.PowerProfiles >/dev/null 2>&1; then
        ok "Un service de profils d'énergie est déjà actif"
    else
        "$SUDO" pacman -S --needed power-profiles-daemon
        "$SUDO" systemctl enable --now power-profiles-daemon.service
        ok "power-profiles-daemon installé et activé"
    fi

    step "Services"
    "$SUDO" systemctl enable --now keyd.service
    "$SUDO" systemctl enable --now bluetooth.service
    ok "keyd et bluetooth activés"

    step "Dossiers Papirus en Catppuccin Mocha Mauve"
    if command -v papirus-folders >/dev/null; then
        "$SUDO" papirus-folders -C cat-mocha-mauve --theme Papirus-Dark
        ok "Couleur des dossiers appliquée"
    else
        warn "papirus-folders introuvable (paquets AUR ignorés ?)"
    fi

    step "Fonds d'écran (catppuccin-wallpapers)"
    mkdir -p "$WALLPAPER_DIR"
    for wp in "${WALLPAPERS[@]}"; do
        dest="$WALLPAPER_DIR/${wp##*/}"
        if [ -f "$dest" ]; then
            ok "${wp##*/} déjà présent"
        elif curl -fsSL "$WALLPAPER_BASE/$wp" -o "$dest"; then
            ok "${wp##*/} téléchargé"
        else
            warn "Échec du téléchargement de ${wp##*/}"
        fi
    done
else
    warn "Réglages annexes ignorés (--skip-extras)"
fi

step "Terminé"
cat <<EOF
Étapes suivantes (voir README.md) :
  1. Déployer les dotfiles :   stow --dir="$REPO_DIR" --target="\$HOME" home
  2. Installer les fichiers système (zsh, keyd, udev) avec sudo
  3. Installer le thème SDDM et remplacer GDM par SDDM
  4. Redémarrer et choisir la session « Sway » dans SDDM
EOF
