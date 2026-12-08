# PC3 · Superviser et assurer le développement des applications logicielles

Projet collaboratif n°3 du Mastère MAALSI (CESI La Rochelle), cas **La Petite Maison de l’Épouvante**.
Équipe : **Alex** (pilotage, usine logicielle), **Loris** (plateformes de déploiement), **Romain** (Kubernetes et sécurité).

Ce dépôt réunit toute la documentation du groupe. Le code de l’app de démo est dans un dépôt à part : [`pc3-petite-maison/pme-catalogue`](https://github.com/pc3-petite-maison/pme-catalogue) (privé, sur GitHub et GitLab).

## Où on en est

| Phase | Dates | État | Fiche |
|---|---|---|---|
| 0 · Lancement | jusqu’au 11 déc. 2026 | En cours | [phase-0](docs/phases/phase-0-lancement.md) |
| 1 · Démarche et socle | jusqu’au 10 janv. | **Terminée** | [phase-1](docs/phases/phase-1-demarche-et-socle.md) |
| 2 · Démos CI/CD et déploiement | 11 janv. → 16 févr. | **Terminée**, validée à trois le 8 déc. | [phase-2](docs/phases/phase-2-demos.md) |
| 3 · Sécurité, schémas, support | 17 févr. → 17 mars | **Bien avancée** : livrables écrits le 8 déc., à relire à trois | [phase-3](docs/phases/phase-3-securite-et-support.md) |
| 4 · Répétitions et soutenance | 19 mars → 5 avril | À faire | [phase-4](docs/phases/phase-4-repetitions.md) |
| 5 · Écrit individuel | avril → 10 mai | À faire | [phase-5](docs/phases/phase-5-ecrit-individuel.md) |

Dates lues dans l’agenda MAALSI A2 au 4 décembre 2026 ; plusieurs créneaux restent à confirmer.

## Choix techniques (validés à trois le 8 décembre 2026)

- **CI/CD** : les deux pipelines tournent. GitHub Actions aujourd’hui, GitLab CI auto-hébergé en Europe quand l’entreprise grandit ([ADR-0001](docs/adr/0001-github-actions-et-coolify.md)).
- **Déploiement** : Kubernetes managé en Europe dès la V1, avec le recrutement d’un DevOps ; Coolify reste l’environnement de démo et de recette ([ADR-0003](docs/adr/0003-kubernetes-des-la-v1-et-architecture.md)).
- **Architecture** : monolithe modulaire, worker séparé, RabbitMQ comme bus d’événements ([ADR-0003](docs/adr/0003-kubernetes-des-la-v1-et-architecture.md)).
- **App de démo** : Node.js 22 + Express 5 (NestJS présenté comme cible pour la vraie plateforme).
- **Analyse de risques** : EBIOS RM allégée.

## Contenu

| Dossier | Ce qu’il contient |
|---|---|
| [`docs/00-sujet`](docs/00-sujet) | Notre synthèse du sujet et de la grille d’évaluation (les documents originaux du CESI ne sont pas publiés ici) |
| [`docs/01-pilotage`](docs/01-pilotage) | Plan d’action complet, compte rendu de la phase 1 |
| [`docs/02-demarche`](docs/02-demarche) | Attributs qualité, métiers et matrice RACI |
| [`docs/03-schemas`](docs/03-schemas) | Cycle DevSecOps, architecture physique, orchestrateur Kubernetes (`.drawio` modifiables + aperçus + explications) |
| [`docs/04-plateformes`](docs/04-plateformes) | Guides Kind et Coolify, grilles de comparaison Coolify / Kubernetes et RabbitMQ / Kafka |
| [`docs/05-ci-cd`](docs/05-ci-cd) | Types de tests dans le pipeline, grille de comparaison GitHub Actions / GitLab CI |
| [`docs/07-securite`](docs/07-securite) | Politique de sécurité : inventaire, scans, supervision, EBIOS RM, incidents, amélioration continue |
| [`docs/08-soutenance`](docs/08-soutenance) | Scénario minuté des démos ; [diaporama de soutenance](https://claude.ai/artifact/PwLU3Xd5agza6LKavSY8Vy) |
| [`docs/phases`](docs/phases) | Une fiche par phase : tâches, responsables, livrables |
| [`scripts`](scripts) | `setup-pc3.sh` (installe et vérifie tout), `relance-pc3.sh` (relance après un redémarrage) |

## Comment travailler dans ce dépôt

Les démos tournent uniquement sur le Mac d’Alex ; on y travaille ensemble. Les livrables de chacun restent dans ce dépôt.

1. Chacun coche ses tâches dans la fiche de sa phase (`- [x]`) et pousse.
2. Les schémas se modifient dans [app.diagrams.net](https://app.diagrams.net) (Fichier → Ouvrir le `.drawio`), puis on réexporte le PNG à côté.
3. Une décision prise en équipe se note dans la fiche de la phase, rubrique « Décisions ».
4. Rien de confidentiel ici : le dépôt est public (pas de mot de passe, de jeton, ni de document du CESI).

## Scripts

Les scripts s’attendent à trouver l’app à côté d’eux. Depuis la racine de ce dépôt, avec un clone de `pme-catalogue` posé dans le même dossier parent :

```bash
APP=../pme-catalogue bash scripts/setup-pc3.sh docker
```

Éteindre et rallumer l’environnement local :

```bash
docker stop pc3-control-plane pc3-worker pc3-worker2
multipass stop coolify
```

```bash
docker start pc3-control-plane pc3-worker pc3-worker2
multipass start coolify
bash scripts/relance-pc3.sh
```
