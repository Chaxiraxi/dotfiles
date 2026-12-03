# SwayFX — Catppuccin Mocha · Frosted Glass

Aide-mémoire. Choisir la session **Sway** dans le gestionnaire de connexion.

## Raccourcis

| Touches | Action |
|---|---|
| `Alt+Entrée` | Terminal (kitty) |
| `Alt+B` | Brave Origin |
| `Alt+N` | Fichiers (Nautilus) |
| `Alt+Q` | Fermer l'application |
| `Alt+D` / `Alt+Espace` | Lanceur (Walker) |
| `Alt+V` | Historique du presse-papiers |
| `Alt+Shift+V` | Notifications + réglages rapides |
| `Alt+.` | Émojis / symboles |
| `Alt+Tab` | Rechercher une fenêtre ouverte |
| `Alt+h/j/k/l` (ou flèches) | Changer le focus |
| `Alt+Shift+h/j/k/l` | Déplacer la fenêtre |
| `Alt+Ctrl+h/j/k/l` | Redimensionner |
| `Alt+1…0` / `Alt+Shift+1…0` | Aller à l'espace / y envoyer la fenêtre |
| `Alt+Shift+Tab` | Espace précédent (aller-retour) |
| `Alt+Shift+A` / `Alt+Shift+D` | Envoyer l'espace courant sur l'écran de gauche / droite |
| `Alt+F` | Plein écran |
| `Alt+Shift+Espace` | Flottant ⇄ mosaïque |
| `Alt+Ctrl+Espace` | Focus flottant ⇄ mosaïque |
| `Alt+Ctrl+B` / `Alt+Ctrl+V` | Diviser horizontalement / verticalement |
| `Alt+W` / `Alt+S` / `Alt+Ctrl+E` | Onglets / pile / bascule de la division |
| `Alt+E` | Fichiers (Nautilus) |
| `Alt+R` | Mode redimensionnement |
| `Alt+-` / `Alt+Shift+-` | Afficher / envoyer au scratchpad (fenêtres minimisées) |
| `Alt+Échap` | Verrouiller |
| `Alt+Shift+E` | Menu d'alimentation |
| `Alt+Shift+C` | Recharger la configuration |
| `Impr` / `Maj+Impr` / `Alt+Impr` | Capture zone (annotation) / écran / fenêtre |

## Gestes

- **Pavé tactile, 3 doigts** : gauche/droite = espace suivant/précédent, haut = lanceur, bas = fermer le lanceur.
- **Écran tactile (mode tablette)** :
  - glisser depuis le bas = clavier virtuel ;
  - depuis le haut = notifications ;
  - depuis la gauche/droite = espace précédent/suivant ;
  - 2 doigts depuis le bas = lanceur ;
  - 3 doigts vers le bas = fermer la fenêtre.

## Notifications

Cliquer (ou toucher) une notification affiche l'espace et la fenêtre de
l'appli qui l'a envoyée, même minimisée (`scripts/focus-notification.sh`,
lancé par SwayNC).

## Écran externe

Une icône apparaît dans la barre quand un écran externe est branché :

- **clic** : kanshi-editor (disposition, résolution, rotation, profils) ;
- **clic droit** : *Étendu*, *Miroir*, ou *Présentation* ▸ écran entier,
  une fenêtre, une zone, figer / reprendre, mise à l'échelle, écran source.

Mêmes modes en ligne de commande : `scripts/display-mode.sh normal|mirror|present|full|window|region|freeze|scaling|output`.

## Mode tablette

Replier l'écran à 180° (ou le bouton **Tablette** des réglages rapides,
`Alt+Shift+V`) active :

- **dock** en bas de l'écran :
  - lanceur, favoris (un point sous l'icône = appli ouverte ; la toucher
    affiche sa fenêtre, puis la suivante) et autres applis ouvertes ;
  - actions sur la fenêtre active : envoyer vers un espace, minimiser,
    flottant, plein écran, fermer ✕ ;
  - bouton du clavier virtuel ;
- **clavier virtuel** automatique, disposé comme un vrai clavier : chiffres
  et Échap en haut, Tab, Maj, puis Ctrl / Super / Alt à gauche de l'espace
  et les flèches à droite. Ctrl, Super, Alt et Maj (à droite) restent
  actives jusqu'au second appui : `Alt` puis `1` = espace 1, `Alt` puis `Q`
  = fermer, `Ctrl` puis `C` = copier ;
- **onglets** : une appli visible par espace, onglets agrandis pour le doigt
  (dispositions d'origine restaurées en repassant en mode portable) ;
- rotation automatique (verrou dans la barre), gestes tactiles, pavé désactivé.

Dans la barre du haut, toucher à nouveau le son, le réseau, le Bluetooth ou
l'horloge referme la fenêtre qu'ils ont ouverte. Le bouton **Clavier** des
réglages rapides affiche le clavier virtuel même en mode portable.

## Fichiers

- `config.d/` : configuration Sway découpée
- `scripts/` : mode tablette, rotation, gestes, captures, inactivité, verrouillage…
- `~/.config/{waybar,walker,swaync,swayosd,hypr,kanshi,kitty,elephant}` (dock : `waybar/dock.jsonc`)
- Clavier virtuel : `~/.local/share/squeekboard/keyboards/` (style : `~/.config/gtk-3.0/gtk.css`)
- Fonds d'écran : `~/Images/Wallpapers` (`scripts/wallpaper.sh image.png` pour changer ; le dernier choisi est réappliqué à l'ouverture de session et sur chaque écran branché)
