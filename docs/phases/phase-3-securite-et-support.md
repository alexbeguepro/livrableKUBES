# Phase 3 · Sécurité, schémas et support (17 février → 17 mars)

Point de contrôle : séances des **18 et 19 mars**, utilisées comme répétition générale devant les intervenants.

## Tâches

- [ ] Politique de sécurité : inventaire du parc applicatif, scans, supervision, analyse de risques EBIOS RM allégée, boucle d’amélioration continue (Romain)
- [ ] Schéma maison des composants Kubernetes : control plane, etcd, scheduler, controller manager, workers, kubelet, kube-proxy (Romain)
- [ ] Version finale de l’architecture physique, en vérifiant les interactions avec le **bus de messages** et les données (Loris)
- [ ] Version finale du cycle DevSecOps (Alex)
- [ ] Support de présentation et scénario minuté des démos (Alex)
- [ ] Vidéo de secours de chaque démo (chaque responsable de démo)

## Rappels

- Le bus de messages n’est ni construit ni démontré : il figure dans l’architecture physique (rôle : faire passer des événements entre services, par exemple « objet proposé au troc »). Réponse prête pour l’oral : RabbitMQ suffit pour une V1, Kafka se justifierait avec de gros volumes.
- Kubernetes reste la cible même si Coolify est retenu pour la V1 : le schéma de l’orchestrateur vaut 2 points.

## Décisions

_(à compléter)_
