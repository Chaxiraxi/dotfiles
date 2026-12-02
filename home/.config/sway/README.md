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

## Écran externe

Une icône apparaît dans la barre quand un écran externe est branché :

- **clic** : kanshi-editor (disposition, résolution, rotation, profils) ;
- **clic droit** : *Étendu*, *Miroir*, ou *Présentation* ▸ écran entier,
  une fenêtre, une zone, figer / reprendre, mise à l'échelle, écran source.

Mêmes modes en ligne de commande : `scripts/display-mode.sh normal|mirror|present|full|window|region|freeze|scaling|output`.

## Mode tablette

Replier l'écran à 180° active : rotation automatique (verrou dans la barre),
clavier virtuel automatique, dock des favoris, gestes tactiles, pavé désactivé.

## Fichiers

- `config.d/` : configuration Sway découpée
- `scripts/` : mode tablette, rotation, gestes, captures, inactivité, verrouillage…
- `~/.config/{waybar,walker,swaync,swayosd,hypr,kanshi,kitty,nwg-dock,elephant}`
- Fonds d'écran : `~/Images/Wallpapers` (`scripts/wallpaper.sh image.png` pour changer ; le dernier choisi est réappliqué à l'ouverture de session et sur chaque écran branché)
