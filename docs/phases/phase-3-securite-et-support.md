# Phase 3 · Sécurité, schémas et support (17 février → 17 mars)

Point de contrôle : séances des **18 et 19 mars**, utilisées comme répétition générale devant les intervenants.
Liste établie le 8 décembre 2026 à partir des consignes, du contexte et de la grille d’évaluation originaux.

## Tâches, par priorité

- [x] **Schéma de l’orchestrateur** ([schéma et explication](../03-schemas/orchestrateur-kubernetes.md)) (2 pts, Romain). La grille attend les « composants / services clés techniques » et une explication qui « permet de comprendre le fonctionnement » : control plane (API server, etcd, scheduler, controller manager), nœuds (kubelet, kube-proxy, runtime), nos pods (site, worker, RabbitMQ). Montrer ce que gère l’hébergeur (control plane managé) et ce que gère notre DevOps. Raconter un scénario : un pod plante, que se passe-t-il ?
- [x] **Politique de sécurité** ([document](../07-securite/politique-de-securite.md)) (2 pts, Romain, Loris). Elle doit protéger « le SI dans lequel l’application est intégrée », pas seulement l’app :
  - [x] Inventaire du parc applicatif : applications chez l’hébergeur français (stock, fournisseurs, CRM), site vitrine sous CMS, site d’Evil Ed, serveur de fichiers de Paris (VPN, Veeam), infrastructure média d’Evil Ed, caisses des magasins, Gmail, échanges CSV manuels, nouvelle plateforme
  - [x] Scans de sécurité : déjà en place dans les deux pipelines (Gitleaks, Semgrep, npm audit, Trivy), à décrire
  - [x] Supervision des applications et des infrastructures : quoi, quels seuils, qui reçoit l’alerte
  - [x] Analyse de risques EBIOS RM allégée : 3 ou 4 scénarios (fuite de données clients, fraude au paiement, rançongiciel sur le serveur de fichiers, abus de l’espace troc), magasin de Londres hors UE (transferts de données, RGPD)
  - [x] Procédure de gestion des incidents de sécurité
  - [x] Boucle d’amélioration continue sur tout le cycle de vie
- [x] **Architecture physique refaite** ([schéma et responsabilités](../03-schemas/architecture-physique.md)) (2 pts, Loris). La grille demande le « regroupement des composants métiers logiques au sein de services physiques » : montrer les modules regroupés dans le site, le worker, le bus de messages et les bases. Pas de nom de technologie. Préparer la responsabilité de chaque composant pour l’oral.
- [x] **Décidé : démo RabbitMQ contre Kafka ajoutée** ([grille et commandes](../04-plateformes/grille-comparaison-rabbitmq-kafka.md)) ; reste à lancer `scripts/mesures-bus.sh` et reporter les chiffres. Ancienne question : : garder Coolify contre Kubernetes comme seule démo des « deux solutions techniques », ou ajouter une démo comparative RabbitMQ contre Kafka (exemple cité par le pilote pour le J3). Estimation : une journée, le bus étant déjà derrière une interface commune.
- [x] **Support de soutenance** ([diaporama](https://claude.ai/artifact/PwLU3Xd5agza6LKavSY8Vy), [scénario des démos](../08-soutenance/scenario-des-demos.md)) (1 + 1 pts, Alex) : organisation du groupe, rôles et outils collaboratifs au début ; au moins 10 minutes de démo ; retour d’expérience à la fin (difficultés, solutions, axes d’amélioration).
- [x] **Tests d’accessibilité (RGAA) et de charge dans le pipeline** (renforce les 2 pts des tests, Alex), reliés aux attributs qualité.
- [x] **Retouches** (Alex) : métiers (le DevOps est recruté, plus seulement proposé), cycle DevSecOps (hooks du poste au commit et au push).
- [ ] Vidéo de secours de chaque démo, tournée sur le Mac d’Alex (chaque responsable de démo).

## Rappels

- Les démos ne tournent que sur le Mac d’Alex. Chacun doit savoir les piloter dessus seul (réaction face à un imprévu : 4 pts sur 12 en individuel ; maîtrise des outils : 3 pts).
- Le bus de messages est construit et démontré : RabbitMQ entre le site et le worker, testé de bout en bout dans le pipeline GitHub.

## Décisions

_(à compléter)_
