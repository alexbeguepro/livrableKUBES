# Plan d’action du PC3

Version du 8 décembre 2026. Le détail des tâches par phase est dans [`docs/phases`](../phases).

## Rôles

Trois chantiers, un responsable et un suppléant chacun. L’individuel compte double : chacun a sa part de démo et doit pouvoir répondre seul aux questions.

| Chantier | Responsable | Suppléant | Contenu | Points au barème |
|---|---|---|---|---|
| A. Usine logicielle | Alex | Romain | App de démo, 2 pipelines CI/CD comparés, types de tests dans le pipeline | 3 + 2 |
| B. Plateformes de déploiement | Loris | Romain | Coolify, démo comparative Coolify / Kubernetes, architecture physique | 3 + 2 |
| C. Kubernetes et sécurité | Romain | Loris | Cluster Kind, schéma de l’orchestrateur, politique de sécurité | 2 + 2 |
| Pilotage et démarche | Alex | tous | Attributs qualité, métiers, cycle DevSecOps, support, planning, REX | 1 + 1 + 2 + 2 |

Côté jury, l’équipe joue un architecte (Alex) et deux développeurs juniors (Loris, Romain). Dans l’écrit individuel, chacun reprend le rôle d’architecte.

## Choix techniques

| Décision | Choix | Alternative | Pourquoi |
|---|---|---|---|
| App de démo | Node.js 22 + Express 5 (NestJS en cible) | Spring Boot | Un langage front/back pour une petite équipe, adapté au temps réel (chat, notifications) |
| CI/CD (démo 1) | GitHub Actions contre GitLab CI, même pipeline | Jenkins contre ArgoCD | Les deux tournent. GitHub Actions aujourd’hui, GitLab CI auto-hébergé quand l’entreprise grandit (ADR-0001) |
| Déploiement (démo 2) | Coolify contre Kubernetes (Kind), même image | Keycloak contre Auth0 | Mesuré le 8 déc. Décision : Kubernetes managé en Europe dès la V1 avec un DevOps recruté ; Coolify pour la démo et la recette (ADR-0003) |
| Orchestrateur | Kubernetes avec Kind | Minikube | Léger, tourne aussi en CI, porte le schéma de l’orchestrateur (2 points) |
| Authentification | Keycloak auto-hébergé, sans démo | Auth0 | Sécurité et hébergement en Europe (RGPD) |
| Bus de messages | RabbitMQ, construit et testé de bout en bout (troc → notification) | Kafka | Routage par sujet adapté aux centres d’intérêt, simple à exploiter. Démo comparative RabbitMQ / Kafka faite (`scripts/mesures-bus.sh`) |
| Scans de sécurité | Analyse statique, dépendances, image dans les deux pipelines | SonarCloud | Montre le « Sec » de DevSecOps en direct |
| Architecture | Monolithe modulaire + worker + bus d’événements | Microservices | Frontières encore mouvantes ; un module s’extrait en service quand la V2 ou la V3 l’impose (ADR-0003) |
| Analyse de risques | EBIOS RM allégée | ISO 27005 | Méthode de l’ANSSI, attendue dans un contexte français |

## Poste de démo

Toutes les démos tournent sur le Mac d’Alex (Kind, Coolify dans une VM Multipass, runner GitHub Actions). Le groupe travaille directement dessus ; chacun continue de produire ses livrables dans ce dépôt. Chacun doit savoir piloter les démos seul sur ce poste.

## Risques et parades

| Risque | Parade |
|---|---|
| Une démo plante le jour J | Vidéo de secours pour chaque démo, tout lancé avant la soutenance |
| Tout repose sur le Mac d’Alex (panne, oubli, batterie) | Vidéos de secours, `setup-pc3.sh` et `relance-pc3.sh` pour tout remonter, chargeur et clé USB le jour J |
| Peu de temps commun entre les alternances | Point hebdo de 30 min, tâches cochées dans ce dépôt, un suppléant par chantier |
| Un membre absent ou en retard | Le suppléant connaît la démo et peut la présenter |
| Limites des offres gratuites (minutes de CI, ressources de la VM) | Pipelines courts, quotas vérifiés |
| Schémas repris du web, interdits | Tous les schémas sont faits par nous |
| Dépassement des 20 minutes | Trois répétitions chronométrées |
| Question imprévue du jury (4 points sur 12) | Chacun sait modifier et relancer la démo d’un autre |

## Checklist avant le jour J

- [ ] Attributs qualité justifiés par le contexte
- [ ] Schéma du cycle DevSecOps fait maison, chaque phase expliquée
- [ ] Métiers décrits avec leurs interactions
- [ ] Architecture physique sans nom de technologie
- [ ] Deux pipelines CI/CD qui tournent, avec tableau forces / faiblesses / limites
- [ ] Démo Coolify contre Kubernetes, avec avantages, inconvénients et limites
- [ ] Schéma maison des composants Kubernetes
- [ ] Types de tests placés dans le pipeline et reliés aux attributs qualité
- [ ] Politique de sécurité : inventaire, scans, supervision, analyse de risques, amélioration continue
- [ ] Slides d’ouverture (organisation) et de conclusion (REX)
- [ ] Vidéos de secours
- [ ] Dernière répétition sous 20 minutes
