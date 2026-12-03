# Dotfiles — SwayFX · Catppuccin Mocha · Frosted Glass

Environnement **SwayFX** moderne et sans friction pour un portable **2-en-1
tactile** (écran pliable à 180°, stylet Wacom), porté depuis GNOME dont il
réutilise les applications et les réglages.

- **Thème** : Catppuccin Mocha, accent Mauve ; effet « verre dépoli » (flou
  SwayFX, coins arrondis, ombres, animations à 200 ms).
- **Mode tablette** automatique quand l'écran est replié, utilisable sans
  clavier : dock tactile (favoris, applis ouvertes, fermer / envoyer la
  fenêtre vers un espace…), clavier virtuel avec Ctrl / Super / Alt,
  onglets agrandis, rotation auto, gestes tactiles depuis les bords.
- **Applis GNOME** par défaut (Papers, Loupe, Nautilus, Calendar…).
- **Zsh** : configuration globale (`/etc/zsh/zshrc`) avec prompt Nerd Font,
  autosuggestions, coloration syntaxique, eza et fastfetch.

> Machine de référence : Lenovo Yoga 83DJ (Intel Arc, écran 2880×1800 @ 120 Hz,
> tactile + stylet Wacom HID 53B7), Arch Linux, SDDM, clavier suisse romand.
> Sur une autre machine, voir [Adapter à son matériel](#adapter-à-son-matériel).

---

## Sommaire

- [Composants](#composants)
- [Structure du dépôt](#structure-du-dépôt)
- [Installation](#installation)
  - [1. Cloner le dépôt](#1-cloner-le-dépôt)
  - [2. Installer les dépendances](#2-installer-les-dépendances)
  - [3. Déployer les dotfiles](#3-déployer-les-dotfiles)
  - [4. Installer les fichiers système](#4-installer-les-fichiers-système)
  - [5. Gestionnaire de connexion SDDM](#5-gestionnaire-de-connexion-sddm)
  - [6. Premier lancement](#6-premier-lancement)
- [Raccourcis](#raccourcis)
- [Adapter à son matériel](#adapter-à-son-matériel)
- [Cohabitation avec GNOME](#cohabitation-avec-gnome)
- [Limites connues](#limites-connues)
- [Mettre à jour et désinstaller](#mettre-à-jour-et-désinstaller)
- [Crédits](#crédits)

---

## Composants

| Rôle | Logiciel | Configuration |
|---|---|---|
| Compositeur | [SwayFX](https://github.com/wlrfx/swayfx) (Sway + flou, ombres, animations) | `~/.config/sway/` |
| Barre | Waybar | `~/.config/waybar/` |
| Lanceur, Alt+Tab, presse-papiers, menu d'alimentation | Walker + Elephant | `~/.config/walker/`, `~/.config/elephant/` |
| Notifications et réglages rapides | SwayNC (clic sur une notification = afficher l'appli qui l'a envoyée) | `~/.config/swaync/`, `sway/scripts/focus-notification.sh` |
| OSD volume / luminosité | SwayOSD | `~/.config/swayosd/` |
| Écran de connexion | SDDM + thème [sddm-astronaut](https://github.com/Keyitdev/sddm-astronaut-theme) « Hyprland Kath » | `/etc/sddm.conf.d/` |
| Verrouillage | hyprlock + swayidle (verre dépoli, reconnaissance faciale Irlume) | `~/.config/hypr/hyprlock.conf`, `sway/scripts/{idle,lock}.sh` |
| Profils d'écrans | kanshi + [kanshi-editor](https://github.com/rene-langer/kanshi-editor) (éditeur graphique) | `~/.config/kanshi/` |
| Écran externe : étendu, miroir, présentation | wl-mirror / wl-present, module Waybar | `sway/scripts/display-mode.sh`, `waybar/display-menu.xml` |
| Terminal | kitty (palette Catppuccin « vive ») | `~/.config/kitty/` |
| Multiplexeur | tmux (truecolor, index à partir de 1, souris) | `~/.config/tmux/tmux.conf` |
| Fond d'écran | awww (transitions animées, appliqué aussi aux écrans branchés en cours de session) | `sway/scripts/wallpaper.sh` |
| Dock (mode tablette) | 2e instance de Waybar | `~/.config/waybar/dock.jsonc`, `dock.css`, `scripts/dock-favorite.sh` |
| Actions sur les fenêtres (dock) | script + menu Walker « Envoyer vers… » | `sway/scripts/window-action.sh`, `~/.config/elephant/menus/window.lua` |
| Onglets tactiles (mode tablette) | script Sway | `sway/scripts/tablet-tabs.sh` |
| Clavier virtuel (mode tablette) | squeekboard, disposition `ch+fr` façon clavier physique (Ctrl, Super, Alt, flèches) | `~/.local/share/squeekboard/keyboards/`, style : `~/.config/gtk-3.0/gtk.css` |
| Gestes tactiles (mode tablette) | lisgd | `sway/scripts/touch-gestures.sh` |
| Rotation automatique | iio-sensor-proxy | `sway/scripts/autorotate.sh` |
| Captures d'écran | grim + slurp + satty | `sway/scripts/screenshot.sh` |
| Thème GTK / icônes / curseur | Catppuccin Mocha Mauve, Papirus-Dark, Catppuccin cursors | `~/.config/gtk-{3,4}.0/` |
| Remappage clavier | keyd (Échap ⇄ Verr. Maj, Maj droite → Retour arrière) | `/etc/keyd/default.conf` |
| Shell | zsh | `/etc/zsh/zshrc` |

## Structure du dépôt

```
dotfiles/
├── README.md
├── install-deps.sh          # installe toutes les dépendances
├── packages/
│   ├── pacman.txt           # paquets des dépôts officiels
│   ├── aur.txt              # paquets AUR
│   └── kanshi-editor/       # PKGBUILD (ni dans les dépôts, ni dans l'AUR)
├── home/                    # paquet stow → déployé dans $HOME
│   ├── .config/
│   │   ├── sway/            # config, config.d/, scripts/, README.md (aide-mémoire)
│   │   ├── waybar/  walker/  elephant/  swaync/  swayosd/  hypr/ (hyprlock)
│   │   ├── kanshi/  kitty/  tmux/  gtk-3.0/  gtk-4.0/  environment.d/
│   │   └── brave-origin-flags.conf  chatgpt-flags.conf  spotify-flags.conf
│   └── .local/share/
│       ├── applications/sway-mimeapps.list
│       └── squeekboard/keyboards/   # clavier virtuel ch+fr avec Ctrl/Super/Alt
├── system/                  # fichiers à copier dans / (root)
│   ├── etc/
│   │   ├── zsh/zshrc
│   │   ├── keyd/default.conf
│   │   ├── sddm.conf.d/      # thème, mise à l'échelle HiDPI, clavier virtuel
│   │   └── udev/rules.d/70-touchscreen-gestures.rules
│   └── usr/share/sddm/themes/sddm-astronaut-theme/Themes/
│       └── hyprland_kath_custom.conf   # thème « Hyprland Kath », flou renforcé
└── docs/
    └── irlume-hyprlock.md   # reconnaissance faciale : verrouillage et SDDM
```

---

## Installation

Prérequis : **Arch Linux** à jour, un gestionnaire de connexion Wayland
(GDM, SDDM…), et un utilisateur avec `sudo`.

### 1. Cloner le dépôt

```sh
git clone https://github.com/<utilisateur>/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

### 2. Installer les dépendances

Le script installe les paquets de `packages/pacman.txt`, `yay` s'il manque,
puis les paquets de `packages/aur.txt`. Il applique ensuite quelques réglages
annexes : service de profils d'énergie s'il n'y en a aucun, activation de
`keyd` et `bluetooth`, dossiers Papirus en mauve, téléchargement des fonds
d'écran Catppuccin dans `~/Images/Wallpapers` (le fond par défaut,
`spacewar.png`, est fourni par le dépôt et déployé à l'étape 3).

```sh
./install-deps.sh              # tout installer
./install-deps.sh --skip-aur   # sans les paquets AUR
./install-deps.sh --skip-extras
SUDO=pkexec ./install-deps.sh  # utiliser pkexec au lieu de sudo
```

> **SwayFX remplace le paquet `sway`** : accepte la suppression de `sway`
> quand pacman la propose.

**kanshi-editor** (ouvert par un clic sur l'icône d'écran externe de la barre)
n'est ni dans les dépôts ni dans l'AUR ; le script ne l'installe pas. Il se
construit avec le PKGBUILD fourni :

```sh
cd packages/kanshi-editor && makepkg -si
```

<details>
<summary>Installation manuelle des dépendances (sans le script)</summary>

```sh
sudo pacman -S --needed $(grep -vE '^\s*(#|$)' packages/pacman.txt)
yay -S --needed $(grep -vE '^\s*(#|$)' packages/aur.txt)

# Profils d'énergie (si ni power-profiles-daemon, ni tlp-pd, ni tuned-ppd)
sudo pacman -S power-profiles-daemon && sudo systemctl enable --now power-profiles-daemon

sudo systemctl enable --now keyd bluetooth
sudo papirus-folders -C cat-mocha-mauve --theme Papirus-Dark

mkdir -p ~/Images/Wallpapers && cd ~/Images/Wallpapers
curl -fLO https://raw.githubusercontent.com/zhichaoh/catppuccin-wallpapers/main/landscapes/evening-sky.png
```
</details>

### 3. Déployer les dotfiles

Les dotfiles sont déployés avec **GNU Stow** : chaque fichier de `home/` devient
un lien symbolique dans `$HOME`, ce qui permet de modifier la config en place
et de la versionner directement.

**Toujours utiliser `--no-folding`** : sans cette option, stow pourrait lier
des dossiers entiers (`~/.config` par exemple) vers le dépôt, et les
applications écriraient alors dans le dépôt.

```sh
cd ~/dotfiles

# 1. Simulation : liste ce qui serait créé et les éventuels conflits
stow --no-folding -n -v --dir="$PWD" --target="$HOME" home

# 2. Déploiement
stow --no-folding -v --dir="$PWD" --target="$HOME" home
```

**En cas de conflit** (fichier déjà présent, par exemple une config par défaut) :

- *Option A — garder la version du dépôt* : sauvegarder puis supprimer les
  fichiers existants, et relancer stow.

  ```sh
  mkdir -p ~/dotfiles-backup
  mv ~/.config/sway ~/dotfiles-backup/   # idem pour chaque fichier en conflit
  ```

- *Option B — reprendre les fichiers existants* : `--adopt` déplace les
  fichiers existants dans le dépôt puis crée les liens. `git diff` montre
  alors les différences avec la version du dépôt ; `git checkout -- .`
  revient à la version du dépôt.

  ```sh
  stow --no-folding --adopt -v --dir="$PWD" --target="$HOME" home
  git diff
  ```

Le fond d'écran par défaut, `home/Images/Wallpapers/spacewar.png`, est déployé
au même titre que la config. Pour en changer :
`~/.config/sway/scripts/wallpaper.sh ~/Images/Wallpapers/autre.png` (le choix
est mémorisé et réappliqué à l'ouverture de session). `wallpaper.sh watch`,
lancé par `30-output.conf`, l'applique aussi à chaque écran branché ensuite.

Enfin, rendre les scripts exécutables (normalement conservé par git) :

```sh
chmod +x ~/.config/sway/scripts/*.sh ~/.config/waybar/scripts/*.sh
```

Avatar de l'écran de verrouillage : hyprlock affiche `~/.config/hypr/avatar.png`,
un lien vers la photo de profil du compte (définie dans les Paramètres GNOME) :

```sh
ln -sfn /var/lib/AccountsService/icons/$USER ~/.config/hypr/avatar.png
```

### 4. Installer les fichiers système

Ces fichiers appartiennent à root : ils sont **copiés**, pas liés.

```sh
cd ~/dotfiles

# Zsh : configuration commune à tous les utilisateurs (prompt, complétion, plugins…)
sudo install -Dm644 system/etc/zsh/zshrc /etc/zsh/zshrc
chsh -s /usr/bin/zsh          # si zsh n'est pas déjà le shell par défaut

# keyd : Échap ⇄ Verr. Maj, Maj droite → Retour arrière
sudo install -Dm644 system/etc/keyd/default.conf /etc/keyd/default.conf
sudo keyd reload

# udev : accès à l'écran tactile pour les gestes (lisgd), sans groupe « input »
sudo install -Dm644 system/etc/udev/rules.d/70-touchscreen-gestures.rules \
    /etc/udev/rules.d/70-touchscreen-gestures.rules
sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=input --action=change
```

> `/etc/zsh/zprofile` est celui fourni par le paquet `zsh` et n'est pas
> modifié. Les réglages personnels (alias, `PATH`…) vont dans `~/.zshrc`.

### 5. Gestionnaire de connexion SDDM

SDDM remplace GDM, avec le thème **Hyprland Kath** de
[sddm-astronaut](https://github.com/Keyitdev/sddm-astronaut-theme) (fond
animé, panneau flouté à gauche). Les paquets (`sddm`, `qt6-svg`,
`qt6-virtualkeyboard`, `qt6-multimedia-ffmpeg`) sont dans `packages/pacman.txt`.

```sh
cd ~/dotfiles
THEME=/usr/share/sddm/themes/sddm-astronaut-theme

# Thème sddm-astronaut et ses polices
sudo git clone -b master --depth 1 https://github.com/keyitdev/sddm-astronaut-theme.git "$THEME"
sudo cp -r "$THEME"/Fonts/* /usr/share/fonts/

# Variante « Hyprland Kath » au flou renforcé (fichier séparé : un git pull du thème ne l'écrase pas)
sudo install -Dm644 system/usr/share/sddm/themes/sddm-astronaut-theme/Themes/hyprland_kath_custom.conf \
    "$THEME/Themes/hyprland_kath_custom.conf"
sudo sed -i 's|^ConfigFile=.*|ConfigFile=Themes/hyprland_kath_custom.conf|' "$THEME/metadata.desktop"

# Réglages SDDM : thème, mise à l'échelle HiDPI (même facteur que Sway), clavier virtuel
sudo install -Dm644 -t /etc/sddm.conf.d system/etc/sddm.conf.d/*.conf

# Remplacer GDM (pris en compte au prochain démarrage ; GDM reste installé)
sudo systemctl disable gdm.service
sudo systemctl enable sddm.service
```

- **Aperçu sans se déconnecter** :
  `sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/sddm-astronaut-theme/`
  (sous Sway, l'aperçu est déjà mis à l'échelle par Sway).
- **Choix de la session** : bouton « Session » en bas du panneau. SDDM retient
  la dernière session utilisée (Sway ou GNOME).
- **Mise à l'échelle** : `hidpi.conf` applique `QT_SCALE_FACTOR=1.6667`, à
  adapter à l'échelle de l'écran (`30-output.conf`).
- **Reconnaissance faciale** : `irlume login enable --apply` relie SDDM
  (voir [docs/irlume-hyprlock.md](docs/irlume-hyprlock.md)).
- **Revenir à GDM** : `sudo systemctl disable sddm && sudo systemctl enable gdm`.

### 6. Premier lancement

1. Redémarrer et choisir la session **Sway** dans SDDM.
2. Au démarrage, Sway applique lui-même le thème GTK, les icônes et le curseur
   (`gsettings`), lance la barre, les notifications, le lanceur, etc.
3. Vérifier la configuration à tout moment :

   ```sh
   sway --validate -c ~/.config/sway/config
   ```

Pour la reconnaissance faciale avec Irlume sur l'écran de verrouillage et
SDDM, voir [docs/irlume-hyprlock.md](docs/irlume-hyprlock.md).

---

## Raccourcis

La touche de modification `$mod` est **Alt** (`config.d/00-variables.conf`).
Aide-mémoire complet : [`home/.config/sway/README.md`](home/.config/sway/README.md).

| Touches | Action |
|---|---|
| `Alt+Entrée` / `Alt+B` / `Alt+N` ou `Alt+E` | Terminal / Brave Origin / Fichiers |
| `Alt+Q` | Fermer la fenêtre |
| `Alt+D` / `Alt+Espace` | Lanceur |
| `Alt+Tab` | Rechercher une fenêtre ouverte |
| `Alt+V` / `Alt+Shift+V` | Presse-papiers / notifications et réglages rapides |
| `Alt+h/j/k/l` / `Alt+Shift+h/j/k/l` | Focus / déplacer la fenêtre |
| `Alt+1…0` / `Alt+Shift+1…0` | Aller à l'espace / y envoyer la fenêtre |
| `Alt+Shift+A` / `Alt+Shift+D` | Envoyer l'espace courant sur l'écran de gauche / droite |
| `Alt+Échap` / `Alt+Shift+E` | Verrouiller / menu d'alimentation |
| `Impr` / `Maj+Impr` / `Alt+Impr` | Capture zone / écran / fenêtre |

**Gestes** :

- **Pavé tactile, 3 doigts** : gauche/droite = espace suivant/précédent,
  haut = lanceur, bas = fermer le lanceur.
- **Écran tactile (mode tablette)** :
  - depuis le bas = clavier virtuel ;
  - depuis le haut = notifications ;
  - depuis la gauche/droite = espace précédent/suivant ;
  - 2 doigts depuis le bas = lanceur ;
  - 3 doigts vers le bas = fermer la fenêtre.

**Mode tablette** (écran replié, ou bouton **Tablette** des réglages rapides) :

- **Dock** : lanceur, favoris (un point sous l'icône = appli ouverte ; la
  toucher affiche sa fenêtre, puis la suivante), autres applis ouvertes,
  actions sur la fenêtre active (envoyer vers un espace, minimiser,
  flottant, plein écran, fermer ✕) et bouton du clavier virtuel.
- **Clavier virtuel** disposé comme un vrai clavier. Ctrl, Super, Alt et Maj
  (à droite) restent actives jusqu'au second appui : `Alt` puis `1` =
  espace 1, `Alt` puis `Q` = fermer, `Ctrl` puis `C` = copier.
- **Onglets** : une appli visible par espace, onglets agrandis ; les
  dispositions d'origine reviennent en mode portable.
- Dans la barre du haut, toucher à nouveau le son, le réseau, le Bluetooth
  ou l'horloge referme la fenêtre ouverte.

Pour revenir à la touche Windows comme `$mod`, inverser les deux lignes
`set $mod` dans `config.d/00-variables.conf`. **Sway n'accepte pas les
commentaires en fin de ligne.**

---

## Adapter à son matériel

Les valeurs propres à la machine de référence se trouvent ici :

| Élément | Valeur actuelle | Fichier(s) |
|---|---|---|
| Écran interne | `eDP-1`, 2880×1800 @ 120 Hz, échelle 1.666667 | `sway/config.d/00-variables.conf` (`$laptop`), `30-output.conf`, `kanshi/config`, `scripts/autorotate.sh`, `scripts/tablet-mode.sh` |
| Écrans externes | profils LG TV, Lenovo L15 (portrait), tout autre écran | `kanshi/config` (modifiable avec kanshi-editor) |
| Disposition clavier | `ch` / `fr` (suisse romand) | `sway/config.d/20-input.conf` |
| Clavier virtuel | `ch+fr` | `~/.local/share/squeekboard/keyboards/ch+fr*.yaml` ; squeekboard choisit le fichier d'après `gsettings get org.gnome.desktop.input-sources sources` (`[('xkb', 'ch+fr')]`) |
| Pavé tactile / souris | accél. plate, vitesses reprises de GNOME | `sway/config.d/20-input.conf` |
| Écran tactile (gestes) | `Wacom HID 53B7 Finger` | `sway/scripts/touch-gestures.sh`, `system/etc/udev/rules.d/70-touchscreen-gestures.rules` |
| Rétroéclairage | `intel_backlight` | `waybar/config.jsonc`, `swaync/config.json` |
| Secteur (veille sur batterie) | `ADP1` | `sway/scripts/idle.sh` |
| Écran de verrouillage | `eDP-1`, tailles en pixels physiques (×1.667), carte 700×900, UID 1000 (`/run/user/1000`), batterie `BAT0` | `hypr/hyprlock.conf`, `sway/scripts/lock.sh` (même taille de carte dans les deux) |
| Écran de connexion | `QT_SCALE_FACTOR=1.6667` | `system/etc/sddm.conf.d/hidpi.conf` |
| Fond d'écran | défaut `~/Images/Wallpapers/spacewar.png`, dernier choix mémorisé dans `~/.local/state/wallpaper` | `sway/scripts/wallpaper.sh` |
| Navigateur | `brave-origin` | `sway/config.d/00-variables.conf` (`$browser`) |
| Favoris du dock | Kitty, Brave, Nautilus, Telegram, ChatGPT, Rnote, Spotify | `waybar/dock.jsonc` (modules `custom/fav#…` et `ignore-list`), icônes dans `waybar/dock.css` |
| Écran du dock | `eDP-1` | `waybar/dock.jsonc` (`output`) |

Commandes utiles pour trouver les bons noms :

```sh
swaymsg -t get_outputs                          # noms et modes des écrans
swaymsg -t get_inputs | grep -E 'identifier|type'
grep -E '^N:' /proc/bus/input/devices          # noms des périphériques (écran tactile)
ls /sys/class/backlight /sys/class/power_supply
```

Si la rotation tourne dans le mauvais sens, inverser `90` et `270` dans
`sway/scripts/autorotate.sh` (et dans `touch-gestures.sh` pour les gestes).

---

## Cohabitation avec GNOME

La session Sway coexiste avec GNOME, mais certains réglages sont **partagés** :

- **`gsettings`** (thème GTK, icônes, curseur, mode sombre) : Sway les applique
  à chaque démarrage, GNOME les voit donc aussi.
- **`~/.config/gtk-4.0/gtk.css`** charge le thème Catppuccin pour toutes les
  applis GTK4/libadwaita, sous GNOME comme sous Sway.
  `gtk-4.0/app-fixes.css` corrige les applis dont le thème écrase les
  couleurs (par exemple les pastilles de couleur de Rnote).
- **`~/.config/environment.d/60-wayland.conf`** (Electron/Qt en Wayland natif,
  curseur) s'applique aux deux sessions.
- **Applications par défaut** : `~/.local/share/applications/sway-mimeapps.list`
  est une copie des valeurs par défaut de GNOME, lue **uniquement** dans la
  session Sway (Epiphany remplacé par Brave). Les choix « Ouvrir avec… » de
  `~/.config/mimeapps.list` restent prioritaires.

## Limites connues

- **Applications XWayland floues** avec une échelle fractionnaire (1.67) : Sway
  agrandit leur image. Il faut les passer en Wayland natif quand c'est possible
  (voir `*-flags.conf`). OnlyOffice (Flatpak) ne peut tourner qu'en X11.
- **Animations SwayFX** : un seul réglage (`animation_duration_ms`), pas de
  courbe ni de glissement entre espaces. Mettre `0` pour les désactiver si un
  bug d'affichage apparaît.
- **Boutons du stylet** : Sway ne permet pas de les réaffecter (comportement
  libinput par défaut : clic milieu / clic droit).
- **Miroir d'écran** : Sway ne sait pas le faire nativement. wl-mirror
  recopie l'écran interne dans une fenêtre plein écran sur l'écran externe
  (bandes noires si les proportions diffèrent ;
  `display-mode.sh mirror '' cover` remplit l'écran en rognant les bords).
  Une présentation « Une fenêtre » montre une zone fixe : elle ne suit pas
  la fenêtre si elle est déplacée.
- **Vue d'ensemble des fenêtres** façon GNOME : non disponible, `Alt+Tab`
  ouvre une recherche de fenêtres.
- **hyprlock** ne met pas ses éléments à l'échelle de l'écran : les tailles de
  `hyprlock.conf` sont en pixels physiques, calculées pour l'écran interne.
  hyprlock ne sait flouter que tout le fond : `lock.sh` prépare la zone de la
  carte, plus floutée, uniquement pour `eDP-1` (sur un écran externe, la
  carte n'a que sa teinte).

## Mettre à jour et désinstaller

```sh
cd ~/dotfiles && git pull
stow --no-folding -R -v --dir="$PWD" --target="$HOME" home   # recrée les liens (nouveaux fichiers)
swaymsg reload
```

Supprimer les liens (les fichiers du dépôt sont conservés) :

```sh
stow --no-folding -D -v --dir="$HOME/dotfiles" --target="$HOME" home
```

Les fichiers système copiés aux étapes 4 et 5 se retirent à la main.

## Crédits

- [Catppuccin](https://catppuccin.com) — palette, thème GTK, curseurs, dossiers Papirus.
- [zhichaoh/catppuccin-wallpapers](https://github.com/zhichaoh/catppuccin-wallpapers) — fonds d'écran (sauf `spacewar.png`).
- [SwayFX](https://github.com/wlrfx/swayfx), [Walker](https://github.com/abenz1267/walker),
  [SwayNC](https://github.com/ErikReider/SwayNotificationCenter),
  [SwayOSD](https://github.com/ErikReider/SwayOSD), [Waybar](https://github.com/Alexays/Waybar).
