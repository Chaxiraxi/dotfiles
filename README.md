# Dotfiles — SwayFX · Catppuccin Mocha · Frosted Glass

Environnement **SwayFX** moderne et sans friction pour un portable **2-en-1
tactile** (écran pliable à 180°, stylet Wacom), porté depuis GNOME dont il
réutilise les applications et les réglages.

- **Thème** : Catppuccin Mocha, accent Mauve ; effet « verre dépoli » (flou
  SwayFX, coins arrondis, ombres, animations à 200 ms).
- **Mode tablette** automatique quand l'écran est replié : rotation auto,
  clavier virtuel, dock, gestes tactiles depuis les bords.
- **Applis GNOME** par défaut (Papers, Loupe, Nautilus, Calendar…).
- **Zsh** : configuration globale (`/etc/zsh/zshrc`) avec prompt Nerd Font,
  autosuggestions, coloration syntaxique, eza et fastfetch.

> Machine de référence : Lenovo Yoga 83DJ (Intel Arc, écran 2880×1800 @ 120 Hz,
> tactile + stylet Wacom HID 53B7), Arch Linux, GDM, clavier suisse romand.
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
  - [5. Premier lancement](#5-premier-lancement)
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
| Notifications et réglages rapides | SwayNC | `~/.config/swaync/` |
| OSD volume / luminosité | SwayOSD | `~/.config/swayosd/` |
| Verrouillage | swaylock-effects + swayidle | `~/.config/swaylock/`, `sway/scripts/idle.sh` |
| Profils d'écrans | kanshi | `~/.config/kanshi/` |
| Terminal | kitty (palette Catppuccin « vive ») | `~/.config/kitty/` |
| Multiplexeur | tmux (truecolor, index à partir de 1, souris) | `~/.config/tmux/tmux.conf` |
| Fond d'écran | awww (transitions animées) | `sway/scripts/wallpaper.sh` |
| Dock (mode tablette) | nwg-dock | `~/.config/nwg-dock/`, `~/.cache/nwg-dock-pinned` |
| Clavier virtuel (mode tablette) | squeekboard | `~/.config/gtk-3.0/gtk.css` |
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
│   └── aur.txt              # paquets AUR
├── home/                    # paquet stow → déployé dans $HOME
│   ├── .config/
│   │   ├── sway/            # config, config.d/, scripts/, README.md (aide-mémoire)
│   │   ├── waybar/  walker/  elephant/  swaync/  swayosd/  swaylock/
│   │   ├── kanshi/  kitty/  tmux/  nwg-dock/  gtk-3.0/  gtk-4.0/  environment.d/
│   │   └── brave-origin-flags.conf  chatgpt-flags.conf  spotify-flags.conf
│   ├── .local/share/applications/sway-mimeapps.list
│   └── .cache/nwg-dock-pinned
├── system/                  # fichiers à copier dans / (root)
│   └── etc/
│       ├── zsh/zshrc
│       ├── keyd/default.conf
│       └── udev/rules.d/70-touchscreen-gestures.rules
└── docs/
    └── irlume-swaylock.md   # reconnaissance faciale sur l'écran de verrouillage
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
d'écran dans `~/Images/Wallpapers`.

```sh
./install-deps.sh              # tout installer
./install-deps.sh --skip-aur   # sans les paquets AUR
./install-deps.sh --skip-extras
SUDO=pkexec ./install-deps.sh  # utiliser pkexec au lieu de sudo
```

> **SwayFX remplace le paquet `sway`** : accepte la suppression de `sway`
> quand pacman la propose.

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

Enfin, rendre les scripts exécutables (normalement conservé par git) :

```sh
chmod +x ~/.config/sway/scripts/*.sh ~/.config/waybar/scripts/*.sh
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

### 5. Premier lancement

1. Se déconnecter et choisir la session **Sway** dans le gestionnaire de
   connexion.
2. Au démarrage, Sway applique lui-même le thème GTK, les icônes et le curseur
   (`gsettings`), lance la barre, les notifications, le lanceur, etc.
3. Vérifier la configuration à tout moment :

   ```sh
   sway --validate -c ~/.config/sway/config
   ```

Pour la reconnaissance faciale avec Irlume sur l'écran de verrouillage, voir
[docs/irlume-swaylock.md](docs/irlume-swaylock.md).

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

Pour revenir à la touche Windows comme `$mod`, inverser les deux lignes
`set $mod` dans `config.d/00-variables.conf`. **Sway n'accepte pas les
commentaires en fin de ligne.**

---

## Adapter à son matériel

Les valeurs propres à la machine de référence se trouvent ici :

| Élément | Valeur actuelle | Fichier(s) |
|---|---|---|
| Écran interne | `eDP-1`, 2880×1800 @ 120 Hz, échelle 1.666667 | `sway/config.d/00-variables.conf` (`$laptop`), `30-output.conf`, `kanshi/config`, `scripts/autorotate.sh`, `scripts/tablet-mode.sh` |
| Écrans externes | profils LG TV, Lenovo L15, projecteur NEC | `kanshi/config` |
| Disposition clavier | `ch` / `fr` (suisse romand) | `sway/config.d/20-input.conf` |
| Pavé tactile / souris | accél. plate, vitesses reprises de GNOME | `sway/config.d/20-input.conf` |
| Écran tactile (gestes) | `Wacom HID 53B7 Finger` | `sway/scripts/touch-gestures.sh`, `system/etc/udev/rules.d/70-touchscreen-gestures.rules` |
| Rétroéclairage | `intel_backlight` | `waybar/config.jsonc`, `swaync/config.json` |
| Secteur (veille sur batterie) | `ADP1` | `sway/scripts/idle.sh` |
| Fond d'écran | `~/Images/Wallpapers/evening-sky.png` | `sway/config.d/00-variables.conf` (`$wallpaper`) |
| Navigateur | `brave-origin` | `sway/config.d/00-variables.conf` (`$browser`) |
| Favoris du dock | Kitty, Brave, Nautilus, Telegram, ChatGPT, Rnote, Spotify | `~/.cache/nwg-dock-pinned` |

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
- **Vue d'ensemble des fenêtres** façon GNOME : non disponible, `Alt+Tab`
  ouvre une recherche de fenêtres.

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

Les fichiers système copiés à l'étape 4 se retirent à la main.

## Crédits

- [Catppuccin](https://catppuccin.com) — palette, thème GTK, curseurs, dossiers Papirus.
- [zhichaoh/catppuccin-wallpapers](https://github.com/zhichaoh/catppuccin-wallpapers) — fonds d'écran.
- [SwayFX](https://github.com/wlrfx/swayfx), [Walker](https://github.com/abenz1267/walker),
  [SwayNC](https://github.com/ErikReider/SwayNotificationCenter),
  [SwayOSD](https://github.com/ErikReider/SwayOSD), [Waybar](https://github.com/Alexays/Waybar).
