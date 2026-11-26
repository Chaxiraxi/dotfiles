# Irlume (reconnaissance faciale) sur l'écran de verrouillage Sway

Procédure manuelle pour relier Irlume à **swaylock** (swaylock-effects), puis
pour revenir en arrière. Irlume ne sait pas relier swaylock tout seul
(`irlume login enable` gère GDM, sudo et polkit, pas swaylock), mais son module
PAM reconnaît swaylock comme un écran de verrouillage.

> **Non officiel** : swaylock ne fait pas partie des écrans testés par Irlume,
> et la caméra est en mode « IR-only » expérimental. Le mot de passe reste
> toujours accepté.

## Comment ça marche une fois activé

- **Entrée sans rien taper** → une tentative de reconnaissance faciale
  (jusqu'à ~25 s, l'anneau de swaylock reste en « vérification »).
- **Taper son mot de passe** puis Entrée → déverrouillage classique, la caméra
  n'est pas utilisée.
- Échec de la reconnaissance → swaylock affiche un échec, il suffit de taper
  le mot de passe.
- Pas besoin de taper `yes` : la confirmation ne concerne que `sudo` / polkit.

## Prérequis

```sh
irlume status          # daemon « running », au moins un profil enrôlé
irlume login status    # gdm-password, sudo et polkit-1 déjà reliés
```

Garder en tête la porte de sortie : **Ctrl+Alt+F3** ouvre un terminal texte
(TTY) depuis lequel on peut se connecter et annuler la procédure (voir
« Dépannage »).

---

## Activation

### 1. Sauvegarder le fichier PAM d'origine

```sh
pkexec cp -a /etc/pam.d/swaylock /etc/pam.d/swaylock.pre-irlume
```

### 2. Ajouter Irlume à `/etc/pam.d/swaylock`

```sh
pkexec tee /etc/pam.d/swaylock >/dev/null <<'EOF'
#
# PAM configuration file for the swaylock screen locker.
# irlume : reconnaissance faciale à la demande (champ vide + Entrée).
# Original : /etc/pam.d/swaylock.pre-irlume
#

auth       sufficient   pam_irlume.so ondemand
auth       include      login
EOF
```

- `sufficient` : un visage reconnu suffit ; sinon PAM passe à la ligne
  suivante (mot de passe).
- `ondemand` : la caméra ne s'allume que si le champ est vide.

### 3. Autoriser l'envoi d'un champ vide dans swaylock

`ignore-empty-password` empêche d'envoyer un champ vide, donc de déclencher
la reconnaissance. On le commente :

```sh
sed -i 's/^ignore-empty-password$/# ignore-empty-password  # désactivé pour irlume/' \
    ~/.config/swaylock/config
```

### 4. Vérifier

```sh
grep -n irlume /etc/pam.d/swaylock
grep -n ignore-empty-password ~/.config/swaylock/config   # doit être commenté
```

### 5. Tester (dans la session Sway)

1. `Alt+Échap` (`$mod+Échap`) pour verrouiller, puis **Entrée** sans rien taper en regardant
   la caméra → l'écran doit se déverrouiller.
2. Verrouiller à nouveau, taper le **mot de passe** → doit déverrouiller sans
   allumer la caméra.
3. Verrouiller, **cacher la caméra**, Entrée à vide → échec, puis le mot de
   passe doit fonctionner.
4. Consulter ce qui s'est passé :

   ```sh
   irlume logs --since 10m
   ```

---

## Désactivation

### 1. Restaurer le fichier PAM d'origine

```sh
pkexec mv /etc/pam.d/swaylock.pre-irlume /etc/pam.d/swaylock
```

Si la sauvegarde a disparu, réécrire le contenu d'origine :

```sh
pkexec tee /etc/pam.d/swaylock >/dev/null <<'EOF'
#
# PAM configuration file for the swaylock screen locker. By default, it includes
# the 'login' configuration file (see /etc/pam.d/login)
#

auth include login
EOF
```

### 2. Rétablir `ignore-empty-password`

```sh
sed -i 's/^# ignore-empty-password  # désactivé pour irlume$/ignore-empty-password/' \
    ~/.config/swaylock/config
```

### 3. Vérifier

```sh
grep -c irlume /etc/pam.d/swaylock                       # doit afficher 0
grep -n '^ignore-empty-password$' ~/.config/swaylock/config
```

Le reste d'Irlume (connexion GDM, `sudo`, polkit) n'est pas touché.

---

## Dépannage

- **Le déverrouillage ne marche plus du tout** : Ctrl+Alt+F3, se connecter,
  puis :

  ```sh
  sudo mv /etc/pam.d/swaylock.pre-irlume /etc/pam.d/swaylock
  pkill -USR1 -x swaylock      # déverrouille la session
  ```

  (Revenir à la session graphique avec Ctrl+Alt+F1 ou F2.) `pkexec` ne
  fonctionne pas depuis un TTY sans agent graphique : utiliser `sudo`.

- **Mise à jour de swaylock-effects** : `/etc/pam.d/swaylock` est un fichier
  de configuration protégé par pacman. La version modifiée est conservée et
  la nouvelle version du paquet arrive en `/etc/pam.d/swaylock.pacnew`.

- **`irlume login reconcile`** et la remise en place automatique d'Irlume
  ignorent swaylock : ils ne modifient ni ne réparent ce fichier.

- **Avant de désinstaller Irlume** (`irlume uninstall`), faire d'abord la
  désactivation ci-dessus : la désinstallation ne retire pas la ligne
  `pam_irlume.so` de `/etc/pam.d/swaylock`. Si `pam_irlume.so` venait à
  manquer, la ligne `sufficient` échouerait et le mot de passe resterait
  utilisable, mais autant garder un fichier propre.
