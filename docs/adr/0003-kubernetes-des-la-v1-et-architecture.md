# ADR-0003 : recruter un DevOps, Kubernetes dès la V1, monolithe modulaire avec RabbitMQ

- **Statut** : accepté (validé par Alex, Loris et Romain)
- **Date** : 8 décembre 2026
- **Remplace** : le point 4 de l'ADR-0001 (« Coolify héberge la V1 »)

## Contexte

- Le contexte autorise de nouvelles embauches « pour garantir la réussite du projet ». L'équipe compte un architecte et deux développeurs juniors ; l'exploitation repose aujourd'hui sur un technicien.
- Plusieurs besoins sont par nature des événements à traiter en différé : notifications du troc selon les centres d'intérêt et la navigation, recommandations à partir des recherches et des achats, synchronisation des stocks des magasins (aujourd'hui en CSV), enchères de la V2.
- La grille attend une architecture qui montre services, données et **messagerie**.
- Démo 2 (8 décembre) : Kubernetes absorbe une panne sans perdre de requête et passe de 2 à 6 instances en quelques secondes ; Coolify est plus simple mais limité à une instance par serveur.

## Décision

1. **Recruter un ou une DevOps / SRE** : plateforme Kubernetes, supervision, sauvegardes, sécurité de l'infrastructure, puis exploitation de GitLab auto-hébergé le jour de la bascule (ADR-0001). Optionnel : un développeur front orienté accessibilité (RGAA).
2. **Kubernetes dès la V1**, managé chez un hébergeur européen (Scaleway Kapsule ou OVHcloud MKS). Coolify reste l'environnement de démonstration et de recette légère.
3. **Monolithe modulaire, pas de microservices** : une application découpée en modules (catalogue, utilisateurs, troc, notifications, puis commandes, contenus…) qui ne se parlent que par leurs interfaces ou par événements.
4. **RabbitMQ comme bus d'événements**, avec un **worker** séparé pour les traitements en différé. Échange de type topic `pme.evenements` ; files partagées pour les workers, copie par pod pour les vues.

## Raisons

- **Pas de microservices dès la V1, même en recrutant** : les frontières entre domaines ne sont pas encore stables ; un mauvais découpage entre modules se corrige en une journée, entre services il faut migrer API, bases et déploiements. La complexité des microservices est surtout d'exploitation (une base par service, cohérence, traces distribuées, versions d'API), et elle grandit avec chaque recrue.
- **Kubernetes dès la V1 parce qu'on recrute le bon profil** : c'est l'exploitation, pas le code, qui rendait Kubernetes trop lourd pour l'équipe initiale. Avec un DevOps, on bénéficie tout de suite de l'auto-réparation, de la montée en charge et des déploiements sans coupure mesurés en démo 2.
- **RabbitMQ plutôt que Kafka** : le routage par sujet (`troc.objet.propose.figurine`) correspond exactement aux notifications par centre d'intérêt ; il est léger et simple à exploiter. Kafka sert aux flux massifs que l'on veut conserver et rejouer : il deviendra pertinent si le suivi de navigation pour les recommandations prend du volume.
- **Prêt pour la suite** : site, worker et broker sont déjà trois briques séparées sur Kubernetes. Un module s'extrait en service le long de ses frontières quand la V2 (enchères) ou la V3 (diffusion vidéo) l'imposera.

## Conséquences

- **Positives** : notifications en direct, traitements lourds sortis du chemin des requêtes, workers ajoutables à chaud, montée en charge indépendante du site et du worker ; architecture démontrée dans l'app fil rouge et testée de bout en bout dans le pipeline (troc → RabbitMQ → worker → notification).
- **Négatives** : un composant de plus à exploiter et à sécuriser (RabbitMQ) ; un poste supplémentaire au budget ; la cohérence entre pods repose sur les événements (vues reconstruites), ce qui demande de la rigueur dans leur conception.
- **À revoir si** : un module a une charge ou un rythme de livraison très différent des autres (il devient un service) ; le volume d'événements de navigation dépasse ce que RabbitMQ absorbe confortablement (Kafka ou RabbitMQ Streams).
