# Dépensio

> Vos dépenses, sous contrôle.

Suivi de dépenses personnelles et de facturation récurrente, avec un tableau de bord web.
Les données restent chez vous : tout tourne en local dans Docker.

## Vue d'ensemble
<img width="1842" height="903" alt="image" src="https://github.com/user-attachments/assets/a3098e70-7487-486c-bdb9-b929f877cf0b" />
<img width="1505" height="409" alt="image" src="https://github.com/user-attachments/assets/d85af6a8-5ada-456f-8147-82390f33b745" />

## Liste des transactions
<img width="1835" height="834" alt="image" src="https://github.com/user-attachments/assets/cc811e5d-5a95-49de-a2d5-88a1459606ba" />

## Dépenses récurrentes
<img width="1856" height="818" alt="image" src="https://github.com/user-attachments/assets/3ca688e9-89c5-48a8-aeb9-4138d16346d9" />

## Dépenses/gains par année
<img width="1818" height="998" alt="image" src="https://github.com/user-attachments/assets/e7ca68d6-ed6a-43f3-90c3-5bf7ee78d792" />

## Dettes 
<img width="1841" height="820" alt="image" src="https://github.com/user-attachments/assets/9736c59d-ed09-4133-84ed-50a2f16ed88f" />

---

## Prérequis

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (Windows, macOS) ou Docker Engine + Docker Compose (Linux)


## Installation

Placez-vous dans le dossier de votre choix, puis :

```bash
git clone https://github.com/SAWICKI-Serguei/depensio.git
cd depensio
```

Créez votre fichier de configuration (facultatif : le port par défaut est 3001) :

```bash
# Windows (cmd)
copy .env.example .env
# Windows (PowerShell), Linux, macOS
cp .env.example .env
```

Ouvrez `.env` pour changer le port si besoin, puis lancez :

```bash
docker compose up --build -d
```

Ouvrez ensuite **https://localhost:3001** (ou le port choisi dans `.env`).

> Le certificat HTTPS est généré localement par Caddy. Le navigateur affiche un
> avertissement au premier accès : c'est normal, acceptez l'exception pour `localhost`.

À la première ouverture, l'application vous demande de **définir un mot de passe**.
Il n'y a ni nom d'utilisateur ni adresse e-mail. Ce mot de passe protège ensuite l'accès au tableau de bord.

## Certificat HTTPS

Pour supprimer la mention « Non sécurisé » sous Windows, lancez Dépensio, puis dans PowerShell :

```powershell
docker cp depensio-https:/data/caddy/pki/authorities/local/root.crt "$env:TEMP\depensio-ca.crt"
certutil -user -addstore Root "$env:TEMP\depensio-ca.crt"
```

Acceptez la confirmation, fermez toutes les fenêtres du navigateur, puis rouvrez https://localhost:3001 (ou votre port).

C'est à faire une seule fois : le certificat du site est renouvelé automatiquement. Il faut recommencer seulement si le volume `caddy-data` est supprimé, ou après un changement de PC, de Windows ou de compte.

Chacun importe le certificat de sa propre installation. Ne partagez jamais le contenu du volume `caddy-data`.

### Démarrage automatique

Dans Docker Desktop, **Settings** → **General**, cochez **Start Docker Desktop when you sign in to your computer**.

## Logos des marques (facultatif)

Les logos ne sont pas fournis dans le dépôt (ce sont des marques déposées).
Sans eux, l'appli utilise un logo de secours ou une pastille avec l'initiale.
Pour les télécharger automatiquement dans `frontend/logos/` :

```bash
# Windows PowerShell
docker run --rm -v "${PWD}:/work" -w /work node:20 node scripts/telecharger-logos.js
# Windows cmd
docker run --rm -v "%cd%:/work" -w /work node:20 node scripts/telecharger-logos.js
# Linux / macOS
docker run --rm -v "$(pwd):/work" -w /work node:20 node scripts/telecharger-logos.js
```

Vous pouvez aussi déposer vos propres fichiers (`nom-de-la-marque.svg`, `.png` ou `.webp`)
dans `frontend/logos/`, puis faire Ctrl+F5 dans le navigateur.

## Commandes utiles

| Action | Commande |
|---|---|
| Arrêter | `docker compose down` |
| Redémarrer | `docker compose up -d` |
| Voir les logs | `docker compose logs --tail=50 app` |
| Réinitialiser le mot de passe | `docker compose exec app node reset-password.js` |
| Mettre à jour | `git pull` puis `docker compose up --build -d` |

## Sauvegarde

Les données sont dans le volume Docker `depensio-data`. Ne lancez jamais
`docker compose down -v` : l'option `-v` supprime ce volume et donc toutes vos données.

## Sécurité

- Accès protégé par mot de passe, en HTTPS local.
- Conçu pour un usage personnel sur votre machine. Pour l'exposer sur Internet,
  ajoutez un nom de domaine, un vrai certificat et durcissez la configuration.

## Licence

SAWICKI Sergueï
