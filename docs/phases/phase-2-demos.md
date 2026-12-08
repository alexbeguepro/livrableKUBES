# Phase 2 · Démos CI/CD et déploiement (11 janvier → 16 février)

**Terminée et validée à trois le 8 décembre 2026**, en avance sur le planning.
Point de contrôle prévu : séance du **17 février**.

## Démo 1 · GitHub Actions contre GitLab CI (Alex, avec Romain)

- [x] Pipeline GitHub Actions : qualité (Biome), tests, secrets (Gitleaks), analyse statique (Semgrep), dépendances (npm audit), construction et scan de l’image (Trivy), publication GHCR (Alex)
- [x] Déploiement sur Kind dans le pipeline, test de fumée et test de bout en bout troc → RabbitMQ → worker → notification (Alex)
- [x] Déploiement automatique sur Coolify par le runner auto-hébergé du Mac d’Alex (Alex)
- [x] Le même pipeline sous GitLab CI : qualité, tests, SAST, détection de secrets, construction et scan de l’image (Alex)
- [x] Types de tests placés dans le pipeline et reliés aux attributs qualité (Alex) : [tests-dans-le-pipeline.md](../05-ci-cd/tests-dans-le-pipeline.md)
- [x] [Grille de comparaison](../05-ci-cd/comparaison-github-actions-gitlab-ci.md) remplie (Alex, Romain)
- [x] Hooks du poste : Lefthook, Biome, Gitleaks ([ADR-0002](../adr/0002-lefthook-et-biome.md))
- [ ] Ajouter les tests d’accessibilité et de charge au pipeline (Alex) : reporté en phase 3

## Démo 2 · Coolify contre Kubernetes (Loris, Romain)

- [x] Déploiement de la même image sur Coolify et sur Kind depuis le pipeline
- [x] Mesures : [grille de comparaison](../04-plateformes/grille-comparaison-coolify-kubernetes.md) et [mesures brutes](../04-plateformes/mesures), script [`mesures-demo2.sh`](../../scripts/mesures-demo2.sh)
- [ ] Scénario de démo minuté : supprimer un pod en direct, passer de 2 à 6 réplicas, revenir à la version précédente ; push puis redéploiement sur Coolify (Loris, Romain) : reporté en phase 4

## Décisions

- **Où tourne Coolify** : dans une VM Multipass du Mac d’Alex, déployé par un runner GitHub Actions installé sur ce Mac.
- **CI/CD** : on garde les deux pipelines. GitHub Actions aujourd’hui, GitLab CI auto-hébergé en Europe quand l’entreprise grandit ([ADR-0001](../adr/0001-github-actions-et-coolify.md)).
- **Plateforme** : Kubernetes managé en Europe dès la V1, avec le recrutement d’un DevOps ; Coolify reste l’environnement de démo et de recette ([ADR-0003](../adr/0003-kubernetes-des-la-v1-et-architecture.md)).
- **Architecture** : monolithe modulaire, worker séparé, RabbitMQ comme bus d’événements ([ADR-0003](../adr/0003-kubernetes-des-la-v1-et-architecture.md)).
- **Poste de démo** : toutes les démos tournent sur le Mac d’Alex. Le groupe y travaille directement ; chacun garde ses livrables dans ce dépôt.
