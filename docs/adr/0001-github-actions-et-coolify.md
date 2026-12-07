# ADR-0001 : GitHub Actions pour la CI/CD, Coolify pour l'hébergement

- **Statut** : proposé (à valider par Alex, Loris et Romain)
- **Date** : 7 décembre 2026

## Contexte

La Petite Maison de l'Épouvante veut livrer son application plus souvent, sans intervention manuelle et sans baisser le niveau de sécurité. L'équipe compte trois personnes et l'entreprise prévoit de grandir.

Nous avons comparé, sur la même application et les mêmes étapes, deux outils de CI/CD (GitHub Actions, GitLab CI) et deux plateformes d'exécution (Kubernetes avec Kind, Coolify). Les mesures sont dans le dépôt de documentation `livrableKUBES` : `docs/05-ci-cd/comparaison-github-actions-gitlab-ci.md` et `docs/04-plateformes/`.

## Décision

1. **GitHub Actions** exécute la chaîne CI/CD : tests, sécurité (Gitleaks, Semgrep, `npm audit`, Trivy), construction et publication de l'image, test sur un cluster Kubernetes éphémère (Kind), puis déploiement.
2. **Coolify** héberge l'application. Le pipeline lui demande de redéployer via son API, depuis un **runner auto-hébergé** installé sur le poste qui fait tourner Coolify.
3. **GitLab CI** est conservé comme pipeline de comparaison, sans déploiement.

## Raisons

- Seul GitHub Actions valide l'application sur Kubernetes **et** la met en ligne sur Coolify à chaque modification.
- L'offre gratuite de GitHub n'a pas de limite d'utilisateurs ; celle de GitLab.com est limitée à 5 utilisateurs et 400 minutes de calcul par mois.
- Coolify apporte l'essentiel de ce dont une petite équipe a besoin (déploiement depuis Git, HTTPS, redémarrage, journaux) sans la charge d'exploitation de Kubernetes.

## Conséquences

- **Positives** : un `git push` suffit pour tester, sécuriser et déployer ; chaque outil de sécurité est choisi et visible dans le fichier de pipeline.
- **Négatives** : les données de GitHub sont hébergées aux États-Unis ; le déploiement Coolify dépend du poste qui héberge le runner (il doit être allumé).
- **À revoir si** : l'entreprise doit garder ses données en Europe (passer à un GitLab auto-hébergé), ou le trafic dépasse ce qu'un seul serveur Coolify peut absorber (passer à Kubernetes, déjà testé dans le pipeline).
