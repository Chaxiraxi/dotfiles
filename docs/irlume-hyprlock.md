# Irlume (reconnaissance faciale) sur l'écran de verrouillage et SDDM

Procédure manuelle pour relier Irlume à **hyprlock**, puis pour revenir en
arrière. Irlume ne sait pas relier hyprlock tout seul (`irlume login enable`
gère SDDM, GDM, sudo et polkit, pas hyprlock), mais son module PAM reconnaît
hyprlock comme un écran de verrouillage.

> **Non officiel** : hyprlock sous Sway ne fait pas partie des écrans testés
> par Irlume. Le mot de passe reste toujours accepté.

## Comment ça marche une fois activé

- **Entrée sans rien taper** → une tentative de reconnaissance faciale
  (le champ affiche « Vérification… »).
- **Taper son mot de passe** puis Entrée → déverrouillage classique, la caméra
  n'est pas utilisée.
- Échec de la reconnaissance → hyprlock affiche l'échec, il suffit de taper
  le mot de passe.
- Pas besoin de taper `yes` : la confirmation ne concerne que `sudo` / polkit.

`hyprlock.conf` contient déjà `ignore_empty_input = false`, indispensable pour
pouvoir envoyer un champ vide.

## Prérequis

```sh
irlume status          # daemon « running », au moins un profil enrôlé
irlume login status    # sddm, sudo et polkit-1 déjà reliés
```

Garder en tête la porte de sortie : **Ctrl+Alt+F3** ouvre un terminal texte
(TTY) depuis lequel on peut se connecter et annuler la procédure (voir
« Dépannage »).

---

## SDDM (écran de connexion)

Rien à faire à la main : une fois SDDM installé, `irlume login enable --apply`
(ou la remise en place automatique d'Irlume) relie `/etc/pam.d/sddm`.
Vérifier :

```sh
sudo irlume login enable      # simulation : « /etc/pam.d/sddm: already correctly wired »
```

Sur l'écran de connexion : champ du mot de passe vide + Entrée → visage.
La connexion par le visage déverrouille aussi le trousseau GNOME si
`irlume keyring arm` a été fait.

---

## hyprlock : activation

### 1. Sauvegarder le fichier PAM d'origine

```sh
sudo cp -a /etc/pam.d/hyprlock /etc/pam.d/hyprlock.pre-irlume
```

### 2. Ajouter Irlume à `/etc/pam.d/hyprlock`

```sh
sudo tee /etc/pam.d/hyprlock >/dev/null <<'EOF'
# PAM configuration file for hyprlock
# the 'login' configuration file (see /etc/pam.d/login)
# irlume (manuel) : Entrée avec un champ vide = visage ; sinon mot de passe.
# Restaurer : cp /etc/pam.d/hyprlock.pre-irlume /etc/pam.d/hyprlock

auth       sufficient   pam_irlume.so unseal ondemand
auth        include     login
EOF
```

- `sufficient` : un visage reconnu suffit ; sinon PAM passe à la ligne
  suivante (mot de passe).
- `ondemand` : la caméra ne s'allume que si le champ est vide.
- `unseal` : même option que pour les écrans de verrouillage reliés par
  Irlume. hyprlock tourne avec les droits de l'utilisateur : Irlume refuse
  donc de libérer le secret du trousseau et se contente de vérifier
  l'identité. Le journal l'indique une fois (`UnsealPassword refused for uid
  1000 (not root)`), c'est attendu.

### 3. Vérifier

```sh
grep -n irlume /etc/pam.d/hyprlock
grep -n ignore_empty_input ~/.config/hypr/hyprlock.conf   # doit valoir false
```

### 4. Tester (dans la session Sway)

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

## hyprlock : désactivation

```sh
sudo mv /etc/pam.d/hyprlock.pre-irlume /etc/pam.d/hyprlock
grep -c irlume /etc/pam.d/hyprlock          # doit afficher 0
```

Si la sauvegarde a disparu, réécrire le contenu d'origine :

```sh
sudo tee /etc/pam.d/hyprlock >/dev/null <<'EOF'
# PAM configuration file for hyprlock
# the 'login' configuration file (see /etc/pam.d/login)

auth        include     login
EOF
```

Le reste d'Irlume (connexion SDDM, `sudo`, polkit) n'est pas touché.

---

## Dépannage

- **Le déverrouillage ne marche plus du tout** : Ctrl+Alt+F3, se connecter,
  puis :

  ```sh
  sudo mv /etc/pam.d/hyprlock.pre-irlume /etc/pam.d/hyprlock
  pkill -USR1 -x hyprlock      # déverrouille la session
  ```

  (Revenir à la session graphique avec Ctrl+Alt+F1 ou F2.) `pkexec` ne
  fonctionne pas depuis un TTY sans agent graphique : utiliser `sudo`.

- **Mise à jour de hyprlock** : `/etc/pam.d/hyprlock` est un fichier de
  configuration protégé par pacman. La version modifiée est conservée et la
  nouvelle version du paquet arrive en `/etc/pam.d/hyprlock.pacnew`.

- **`irlume login reconcile`** et la remise en place automatique d'Irlume
  ignorent hyprlock : ils ne modifient ni ne réparent ce fichier.

- **Avant de désinstaller Irlume** (`irlume uninstall`), faire d'abord la
  désactivation ci-dessus : la désinstallation ne retire pas la ligne
  `pam_irlume.so` de `/etc/pam.d/hyprlock`.
