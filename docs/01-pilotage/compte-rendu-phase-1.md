# Compte rendu — phase 1 « Démarche et socle »

Préparé le 4 décembre 2026, **à valider par Alex, Loris et Romain** avant de lancer la phase 2.

## Ce qui est prêt

| Livrable | Fichier | État |
|---|---|---|
| Attributs qualité (6, justifiés, avec cibles et types de tests) | `docs/02-demarche/attributs-qualite.md` | Version 1 à relire |
| Métiers, interactions et matrice RACI | `docs/02-demarche/metiers-et-interactions.md` | Version 1 à relire |
| Schéma du cycle DevSecOps | `docs/03-schemas/cycle-devsecops.drawio` (+ aperçu PNG/SVG) | Version 1, modifiable dans draw.io |
| Schéma d'architecture physique, sans technologies | `docs/03-schemas/architecture-physique.drawio` (+ aperçu PNG/SVG) | Version 1, modifiable dans draw.io |
| App fil rouge Node.js (API catalogue + page web) | `03-app-fil-rouge/` | 11 tests qui passent (5 unitaires, 6 d'intégration) |
| Dockerfile, config Kind, manifests Kubernetes | `03-app-fil-rouge/Dockerfile`, `deploy/` | Écrits, **pas encore exécutés** (voir plus bas) |
| Guide Kind (installation par poste + gestes de démo) | `docs/04-plateformes/guide-kind.md` | Prêt pour Romain |
| Guide VM + Coolify | `docs/04-plateformes/guide-coolify.md` | Prêt pour Loris |
| Grille de comparaison Coolify / Kubernetes | `docs/04-plateformes/grille-comparaison-coolify-kubernetes.md` | Vide, à remplir en phase 2 |

Les schémas `.drawio` s'ouvrent sur app.diagrams.net (Fichier → Ouvrir) ou dans l'extension draw.io de VS Code. Ils sont faits par nous, comme l'exige la consigne.

## Avancement au 4 décembre, 14 h 20

- [x] Organisation GitHub `pc3-petite-maison` et dépôt privé `pme-catalogue` créés, code poussé : https://github.com/pc3-petite-maison/pme-catalogue
- [x] Groupe GitLab `pc3-petite-maison` et projet `pme-catalogue` créés, code poussé : https://gitlab.com/pc3-petite-maison/pme-catalogue
- [x] Image Docker construite sur le Mac d'Alex. Le premier essai a révélé un bug de droits (l'utilisateur non root ne lisait pas les fichiers), corrigé dans le Dockerfile avec `--chown=node:node`.
- [x] VM Multipass + Coolify installés sur le Mac d'Alex, compte root créé.
- [x] Image corrigée testée (`/health` répond) et déployée sur Kind : cluster à 3 nœuds en v1.37.0, 2 pods répartis sur les deux workers, app joignable sur http://localhost:8080.
- [x] App déployée sur Coolify depuis GitHub (GitHub App `coolify-pc3` limitée au dépôt `pme-catalogue`, build Dockerfile, health check du Dockerfile au vert) : http://pme-catalogue.192.168.252.2.sslip.io
- [x] Variables `PLATFORM=Coolify` et `APP_VERSION=0.1.0` ajoutées (runtime seulement) : la page affiche « Version 0.1.0 — déployée sur Coolify ».

**À retenir pour la grille de comparaison Coolify / Kubernetes** : premier déploiement Coolify en environ 15 minutes de configuration, build + mise en ligne en 1 min 30 ; les clés de déploiement étaient désactivées par défaut sur l'organisation GitHub, d'où le choix d'une GitHub App (moindre privilège) ; avec une VM locale, pas de redéploiement automatique (GitHub ne peut pas joindre les webhooks).
- [ ] Loris et Romain : refaire l'installation sur leur propre poste avec `guide-coolify.md` et `guide-kind.md`. Tout a été fait sur le Mac d'Alex ; chacun doit savoir manipuler les outils, l'individuel comptant double.
- [ ] Ajouter Loris et Romain comme membres de l'organisation GitHub et du groupe GitLab.

## Décisions à valider

1. **Les 6 attributs et leurs cibles chiffrées** : ce sont des propositions de notre part, le sujet n'en donne aucune. Sont-elles réalistes ? (99,5 % de disponibilité, réponse en moins de 500 ms, 5 fois le trafic moyen pendant le festival)
2. **Deux recrutements proposés** dans les métiers (DevOps, puis référent sécurité). Le sujet dit que de nouvelles embauches sont possibles.
3. **Le découpage en 10 services** de l'architecture physique : trop fin pour une V1 ? On peut regrouper (par exemple chat et troc).
4. **Node.js + Express : validé par Alex.** Justification : temps réel (chat, notifications) bien servi par les E/S non bloquantes, un seul langage front/back pour une petite équipe, images légères. Express pour le POC ; NestJS (TypeScript, toujours sur Node.js) présenté comme cible pour structurer le code. Limites à assumer : calculs lourds (recommandation) dans un service à part, Java plus courant pour les gros systèmes transactionnels.
5. **Le dépôt des livrables** : toute la documentation est dans le dépôt public `alexbeguepro/livrableKUBES`.

## Points à remonter à Arnaud Bunel le 11 décembre

- Valider la comparaison Coolify / Kubernetes comme « 2 solutions techniques ».
- Confirmer la date de soutenance (5 avril ?) et si une vidéo de démo de secours est acceptée.
- Le « magasin de Paris » cité dans le contexte : on le traite comme un local technique (serveur de fichiers, station Mac) et non comme un magasin. Est-ce acceptable ?

## Prochaine étape après validation

Phase 2 (11 janvier au 16 février) : les deux pipelines, le déploiement réel sur Coolify et sur Kind, et le placement des types de tests dans le pipeline.
