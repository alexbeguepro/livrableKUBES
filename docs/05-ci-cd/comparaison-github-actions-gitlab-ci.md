# Comparaison GitHub Actions / GitLab CI — démo 1

Les deux pipelines font la même chose sur le même code (`pme-catalogue`) : tests, analyses de sécurité, construction et scan de l’image, publication dans le registre, déploiement.
Fichiers : `.github/workflows/ci-cd.yml` et `.gitlab-ci.yml` dans le dépôt de l’app.

On remplit la grille **à partir de ce qu’on observe en faisant tourner les deux pipelines**, pas de ce qu’on a lu.

| Critère | GitHub Actions | GitLab CI | Ce que ça implique pour la Petite Maison |
|---|---|---|---|
| Mise en route (premier pipeline vert) | | | |
| Durée d’un pipeline complet | | | |
| Lisibilité du fichier de pipeline | | | |
| Analyses de sécurité | Outils ajoutés à la main (secrets, analyse statique, dépendances, image) | Analyse statique et secrets fournis par GitLab en une ligne ; dépendances avancées payantes | |
| Déploiement sur Kubernetes dans la CI | Cluster Kind créé dans le pipeline, test de fumée | Demande Docker-in-Docker : non fait sur les runners partagés | |
| Registre d’images | GitHub (ghcr.io) | Intégré au projet GitLab | |
| Hébergement en Europe | Données aux États-Unis par défaut ; résidence UE seulement en Enterprise Cloud payant | Auto-hébergeable gratuitement en France | |
| Coût quand l’entreprise grandit | | | |
| Limites constatées | | | |

**Choix provisoire** : GitHub Actions. À confirmer ou à revoir une fois la grille remplie.

## Premières observations (7 décembre)

- Côté GitLab, les modèles d’analyse statique et de détection de secrets s’ajoutent en deux lignes : un vrai avantage pour une petite équipe.
- Côté GitHub, on a pu créer un vrai cluster Kubernetes à trois nœuds pendant le pipeline et y tester l’app : plus difficile à faire sur les runners partagés de GitLab.
- Ni l’un ni l’autre ne peut joindre notre Coolify sur une VM locale : le déploiement vers Coolify reste désactivé tant qu’il n’est pas joignable.

## Ce que les premiers passages ont révélé (7 décembre)

| Passage | Outil | Résultat | Ce qu’on en retient |
|---|---|---|---|
| GitHub n°1 | Analyse statique | Bloqué : 6 actions désignées par une étiquette modifiable (`@v4`) | Une étiquette peut être déplacée vers du code malveillant : chaque action est maintenant figée sur l’empreinte de sa version |
| GitHub n°2 | Scan de l’image | Bloqué : faille critique dans npm, livré avec l’image Node | npm ne sert pas à l’exécution : il est retiré de l’image finale (moins de surface d’attaque) |
| GitLab n°1 et n°2 | — | Fichier refusé avant tout lancement | Un job nommé `image` entre en conflit avec un mot réservé de GitLab CI : renommé `construction-image` |

À raconter à l’oral : le pipeline a bloqué deux fois sur des failles réelles, dont une dans **notre propre configuration**, avant que quoi que ce soit ne soit déployé. C’est la démarche DevSecOps en action.
