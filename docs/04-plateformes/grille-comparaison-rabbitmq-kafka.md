# Démo comparative : RabbitMQ contre Kafka

Deuxième « solution technique » comparée, à côté de Coolify / Kubernetes. Les consignes citent explicitement les brokers de messages (« RabbitMQ vs Kafka »), et le pilote les donne en exemple pour le J3.

**Principe de la démo** : la même app, le même scénario (Lucie propose une figurine, Morgane est notifiée), deux brokers. Le code des modules ne change pas : seul l’adaptateur du bus diffère (`src/bus/rabbitmq.js` et `src/bus/kafka.js`), choisi au démarrage par une variable d’environnement.

## Lancer la démo (sur le Mac d’Alex)

Depuis le dossier de l’app (`livrables/phase-1/03-app-fil-rouge`) :

```
docker compose --profile kafka up -d --build
```

- http://localhost:3000 : l’app sur **RabbitMQ** (pied de page « Bus d’événements : RabbitMQ »), console sur http://localhost:15672
- http://localhost:3001 : la même app sur **Kafka** (« Bus d’événements : Kafka »)

Mesures chiffrées (environ 3 minutes), écrites dans `mesures/bus-AAAAMMJJ-HHMM.md` :

```
bash scripts/mesures-bus.sh
```

Montrer ce que seul Kafka sait faire, **relire l’historique** des événements déjà traités :

```
docker compose --profile kafka exec kafka /opt/kafka/bin/kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic pme.evenements --from-beginning --property print.key=true --timeout-ms 5000
docker compose --profile kafka exec kafka /opt/kafka/bin/kafka-consumer-groups.sh --bootstrap-server localhost:9092 --describe --group pme.notifications.troc
```

Côté RabbitMQ, la console montre la file `notifications.troc` vide : un message lu et acquitté est effacé.

Tout arrêter :

```
docker compose --profile kafka --profile mesures down
```

Les mêmes mesures et le test de bout en bout sur les deux brokers tournent aussi dans GitHub Actions (workflow « Comparaison des brokers », lançable à la main).

## Grille de comparaison

| Critère | RabbitMQ | Kafka | Pour nous |
|---|---|---|---|
| Modèle | Files de messages : un message lu et acquitté disparaît | Journal d’événements : les messages restent, chaque groupe avance à son rythme | Nos besoins V1 sont des **tâches** (notifier, synchroniser) : modèle file |
| Routage | Fait par le broker : échange « topic », motifs `*` et `#`, chaque file ne reçoit que ce qui la concerne | Aucun : un groupe lit tout le sujet et **filtre lui-même** les clés | Notifications par centre d’intérêt : avantage RabbitMQ |
| Répartition entre workers | File partagée : tour de rôle, message par message | Groupe : partitions réparties entre membres ; pas plus de workers utiles que de partitions | Équivalent à notre échelle |
| Ordre | Par file | Par partition (par clé) | Peu important pour nous |
| Relecture de l’historique | Non (sauf « Streams », extension récente) | **Oui**, pendant toute la rétention | Utile plus tard pour les recommandations (comportement de navigation) |
| Garantie de livraison | Confirmations du broker + acquittement après traitement | Écriture confirmée par les répliques (acks) + position validée après traitement | Équivalent |
| Exploitation | Un conteneur, console web intégrée, peu de réglages | JVM, réglages de partitions, de rétention et de réplication ; 3 nœuds conseillés en production | Avantage RabbitMQ pour une petite équipe |
| Ressources | 95 Mo de mémoire | 394 Mo de mémoire | Avantage RabbitMQ |
| Démarrage à froid | 6 s | 9 s | Équivalent |
| Latence et débit | 0,7 ms, 3 040 msg/s | 7,1 ms, 800 msg/s (envoi un par un) | Avantage RabbitMQ à notre échelle |
| Offres managées en Europe | Oui | Oui (plus coûteuses) | |

## Mesures

Run GitHub Actions « Comparaison des brokers » n°5 du 8 décembre 2026 (Linux x86_64, un nœud par broker), mesuré à travers l’interface commune du bus de l’app. Fichier brut : [`mesures/bus-20261208-1331.md`](mesures/bus-20261208-1331.md).

| Critère | RabbitMQ | Kafka |
|---|---|---|
| Démarrage à froid jusqu’à « sain » | 6 s | 9 s |
| Publication confirmée, médiane / p95 | 1,2 / 10,6 ms | 2,8 / 6,0 ms |
| Latence de bout en bout, médiane / p95 / p99 | 0,7 / 4,1 / 42,4 ms | 7,1 / 14,5 / 21,7 ms |
| Débit en rafale, de bout en bout | 3 040 msg/s | 800 msg/s |
| Mémoire après les mesures | 95 Mo | 394 Mo |
| Taille de l’image | 95 Mo | 204 Mo |

Le même run vérifie aussi le parcours complet de l’app sur chaque broker : un objet proposé au troc déclenche la notification de Morgane, sur RabbitMQ comme sur Kafka.

**Lecture** : RabbitMQ est dix fois plus réactif en médiane, quatre fois moins gourmand en mémoire et démarre plus vite. Kafka a une latence plus régulière (p99 plus bas) mais son débit est ici **sous-estimé** : notre adaptateur envoie et confirme chaque message un par un, alors que Kafka est conçu pour les regrouper par lots.

Un piège découvert pendant la mise au point : un **nouveau groupe Kafka démarre à la fin du journal** et manque les messages publiés pendant les quelques instants où il fixe sa position. RabbitMQ, lui, garde les messages dans la file dès l’abonnement.

## Limites de la comparaison (à dire au jury)

- Un seul nœud par broker, sur un poste : on compare des ordres de grandeur, pas des performances de production. Kafka est conçu pour des débits très supérieurs à ceux qu’on mesure ici, sur plusieurs nœuds.
- L’adaptateur Kafka reproduit le routage par motifs côté client : chaque instance lit tous les événements puis jette ceux qui ne la concernent pas. Avec beaucoup d’événements et de types différents, c’est du trafic et du calcul perdus ; avec Kafka, on découperait plutôt en plusieurs sujets.

## Conclusion

**RabbitMQ pour la V1** ([ADR-0003](../adr/0003-kubernetes-des-la-v1-et-architecture.md)) : routage par sujet natif, exploitation simple, ressources modestes, adapté à des tâches. **Kafka quand on aura un flux d’événements massif à conserver et rejouer**, typiquement le suivi de navigation pour les recommandations (V2) ; les deux peuvent alors coexister.
