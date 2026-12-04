# Guide — VM Linux avec Coolify

Objectif de la phase 1 : **une instance Coolify qui tourne et déploie l'app fil rouge.** Responsable : Loris.
Durée estimée : 1 h.

Coolify est un PaaS auto-hébergé, comparable à Heroku ou Vercel mais installé sur notre propre serveur. Il construit l'image depuis le dépôt Git, gère le HTTPS et redéploie à chaque push.

## 1. Choisir où l'installer

| Option | Avantages | Inconvénients |
|---|---|---|
| **VM locale avec Multipass** (recommandé pour la phase 1) | Gratuit, rien à exposer sur Internet | Tourne seulement quand le poste est allumé ; pas de déploiement automatique depuis GitHub sans exposer la VM |
| **Petit VPS hébergé en Europe** | Joignable par les pipelines, plus proche du vrai contexte | Payant, à sécuriser (pare-feu, mises à jour) |

Exigences minimales de Coolify : 2 cœurs, 2 Go de RAM, 10 Go de disque libre, une distribution Linux supportée comme Ubuntu LTS ([documentation Coolify](https://coolify.io/docs/start-with-self-hosted)). On prévoit 4 Go de RAM pour être à l'aise.

## 2. Créer la VM (Multipass)

```bash
# macOS : brew install --cask multipass   ·   Linux : sudo snap install multipass   ·   Windows : installeur sur multipass.run
multipass launch 24.04 --name coolify --cpus 2 --memory 4G --disk 30G
multipass info coolify      # noter l'adresse IPv4
multipass shell coolify
```

## 3. Installer Coolify

Dans la VM :

```bash
sudo -i
curl -fsSL https://cdn.coollabs.io/coolify/install.sh | bash
```

Ouvrir ensuite `http://<IP de la VM>:8000` et **créer le compte administrateur tout de suite** : la première personne qui arrive sur la page d'inscription devient administrateur de l'instance.

## 4. Déployer l'app fil rouge

1. Pousser l'app fil rouge sur le dépôt du groupe (GitHub ou GitLab).
2. Dans Coolify : *Projects* → nouveau projet `pc3` → *Add resource* → *Public repository* (ou dépôt privé via l'app GitHub).
3. Build pack : **Dockerfile**. Port exposé : **3000**.
4. Variables d'environnement : `PLATFORM=Coolify`, `APP_VERSION=0.1.0`.
5. Health check : chemin `/health`.
6. *Deploy*, puis ouvrir l'URL donnée par Coolify. La page affiche « déployée sur Coolify ».

## 5. Les gestes à savoir refaire en démo

- Pousser un commit et montrer le redéploiement automatique (VPS) ou manuel (VM locale).
- Revenir à la version précédente depuis l'historique des déploiements.
- Montrer les journaux et les métriques de base dans l'interface.
- Essayer de passer à plusieurs instances, et noter ce que ça demande : c'est un point clé de la comparaison avec Kubernetes.

## 6. Arrêter et supprimer

```bash
multipass stop coolify      # garder la VM pour plus tard
multipass delete --purge coolify
```
