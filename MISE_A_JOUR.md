# Mettre à jour Dépensio sans perdre ses données

Faites les étapes dans l'ordre. **Ne supprimez jamais le dossier de Dépensio** pour réinstaller.

Dans les commandes, `~/depensio` est le dossier d'installation : adaptez-le au vôtre.

## 1. Arrêter Dépensio

Utilisez la commande qui correspond à votre installation (remplacez `depensio` par le nom de votre service) :

- Service Linux : `sudo systemctl stop depensio`
- PM2 : `pm2 stop depensio`
- Docker Compose (depuis le dossier) : `docker compose stop`

## 2. Sauvegarder

    cp -a ~/depensio ~/depensio-sauvegarde-$(date +%F_%H%M)

Si vos données sont en dehors de ce dossier (volume Docker, base de données séparée), sauvegardez-les aussi. Vérifiez que la sauvegarde contient bien vos données avant de continuer.

## 3. Récupérer la nouvelle version

Installation avec `git clone` :

    cd ~/depensio
    git pull --ff-only

En cas de message d'erreur, arrêtez-vous là. N'utilisez pas `git reset --hard` ni `git clean`, qui peuvent effacer des fichiers.

Installation depuis un ZIP : téléchargez la nouvelle version et remplacez uniquement les fichiers de l'application (par exemple `index.html` et `login.html`), aux mêmes emplacements. Ne touchez pas aux fichiers de données ni de configuration.

## 4. Redémarrer

- Service Linux : `sudo systemctl start depensio`
- PM2 : `pm2 start depensio`
- Docker Compose : `docker compose up -d --build` (n'utilisez jamais `docker compose down -v`, qui supprime les volumes)

## 5. Vérifier

Rechargez la page avec Ctrl + F5. Contrôlez le numéro de version en bas du menu, puis vos transactions et récurrents.

En cas de problème : arrêtez Dépensio, renommez le dossier actuel (ne le supprimez pas), remettez la sauvegarde à sa place et redémarrez.

## Données gardées dans le navigateur

Les **dettes**, les **emojis personnalisés** et le délai de verrouillage sont enregistrés dans le navigateur, pas sur le serveur.

- La sauvegarde du serveur ne les contient pas.
- Une mise à jour ne les efface pas, tant que vous gardez le même navigateur et la même adresse (même nom ou IP, même port).
- N'effacez pas les données de site du navigateur.
