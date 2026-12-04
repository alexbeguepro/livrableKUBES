# Phase 1 · Démarche et socle (jusqu’au 10 janvier)

Compte rendu détaillé : [compte-rendu-phase-1.md](../01-pilotage/compte-rendu-phase-1.md).

## Livrables

- [x] Attributs qualité (6, justifiés, avec cibles et types de tests) — [attributs-qualite.md](../02-demarche/attributs-qualite.md)
- [x] Métiers, interactions et matrice RACI — [metiers-et-interactions.md](../02-demarche/metiers-et-interactions.md)
- [x] Schéma du cycle DevSecOps, v1 — [cycle-devsecops.drawio](../03-schemas/cycle-devsecops.drawio)
- [x] Schéma d’architecture physique sans technologies, v1 — [architecture-physique.drawio](../03-schemas/architecture-physique.drawio)
- [x] App de démo Node.js, 11 tests, Dockerfile, manifests Kubernetes — dépôt `pme-catalogue`
- [x] Cluster Kind à 3 nœuds sur le poste d’Alex, app joignable sur `localhost:8080`
- [x] Coolify sur une VM Multipass, app déployée depuis GitHub via une GitHub App

## Reste à faire avant de clore la phase

- [ ] Relire et valider à trois les cibles des attributs qualité (tous)
- [ ] Valider le découpage de l’architecture en 10 services, peut-être trop fin pour une V1 (tous)
- [ ] Valider les deux recrutements proposés : DevOps, puis référent sécurité (tous)
- [ ] Refaire l’installation de Kind sur son poste avec le [guide Kind](../04-plateformes/guide-kind.md) (Romain, Loris)
- [ ] Refaire l’installation de Coolify sur son poste avec le [guide Coolify](../04-plateformes/guide-coolify.md) (Loris, Romain)

Pourquoi refaire chez soi : l’évaluation individuelle compte double et note la maîtrise des outils. Chacun doit savoir lancer et réparer sa démo seul.

## Points notés pour la grille de comparaison

- Coolify : environ 15 min de configuration pour le premier déploiement, 1 min 30 par mise en ligne.
- Les clés de déploiement sont désactivées par défaut sur une organisation GitHub : on a utilisé une GitHub App limitée au dépôt (moindre privilège).
- Coolify sur une VM locale n’est pas joignable par GitHub : pas de redéploiement automatique.
