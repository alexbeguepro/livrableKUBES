# Scénario minuté des démos (10 minutes, sur le Mac d’Alex)

Support : [diaporama de soutenance](https://claude.ai/artifact/PwLU3Xd5agza6LKavSY8Vy) (notes de l’orateur sur chaque slide). Chacun doit savoir jouer **toutes** les étapes : on tourne au clavier pendant les répétitions.

## La veille et 15 minutes avant

```
docker start pc3-control-plane pc3-worker pc3-worker2
multipass start coolify
bash scripts/relance-pc3.sh
cd ~/actions-runner && ./svc.sh start
```

Ouvrir à l’avance : GitHub Actions, GitLab Pipelines, http://localhost:8080 (Kind) en deux fenêtres (Lucie et Morgane), l’app Coolify, un terminal dans le dossier de l’app. Lancer `docker compose --profile kafka up -d --build` (RabbitMQ sur 3000, Kafka sur 3001).

## Démo 1 · CI/CD (5 min, Alex au discours, Romain au clavier)

| Minute | Geste | À dire |
|---|---|---|
| 0:00 | Modifier un texte du site, `git commit` | Les hooks bloquent secrets et code fragile avant même le commit |
| 0:45 | `git push github main` puis `git push gitlab main` | Le même code part sur les deux plateformes |
| 1:15 | Ouvrir GitHub Actions | Qualité, tests et sécurité en parallèle, puis image scannée |
| 2:30 | Ouvrir GitLab | SAST et secrets fournis par GitLab, plus court, sans déploiement |
| 3:30 | Revenir sur GitHub, job Kind | Vrai Kubernetes, test de bout en bout, accessibilité, charge (résumé du run) |
| 4:30 | Ouvrir l’app Coolify | Mise en ligne par le runner du Mac, sans action manuelle |

**Imprévu préparé** : casser un test (`assert` faux), pousser : le pipeline s’arrête, aucune image n’est publiée.

## Démo 2 · Solutions techniques (5 min, Loris et Romain)

| Minute | Geste | À dire |
|---|---|---|
| 0:00 | Fenêtre Lucie : publier une figurine ; fenêtre Morgane : la notification arrive | Le parcours troc → broker → worker → notification |
| 1:00 | `kubectl -n pc3 delete $(kubectl -n pc3 get pod -l app=catalogue -o name \| head -1) --wait=false` puis `kubectl -n pc3 get pods -w` | Pod recréé, l’autre réplique sert les requêtes : rien de perdu |
| 2:00 | `kubectl -n pc3 scale deployment catalogue --replicas=6` | De 2 à 6 instances en quelques secondes |
| 2:45 | Coolify : bouton Redeploy | Plus simple, mais une instance par serveur |
| 3:30 | http://localhost:3001 : même scénario sur Kafka | Une variable d’environnement change le broker |
| 4:15 | `docker compose --profile kafka exec kafka /opt/kafka/bin/kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic pme.evenements --from-beginning --property print.key=true --timeout-ms 5000` | Kafka garde et rejoue l’historique ; RabbitMQ efface un message lu |

Revenir à 2 répliques après la démo : `kubectl -n pc3 scale deployment catalogue --replicas=2`.

## Si une démo plante

1. Ne pas chercher plus de 30 secondes : passer à la vidéo de secours.
2. Dire ce qui a planté et comment on le diagnostiquerait (journaux du pod, run du pipeline) : c’est le critère « réaction face à un imprévu » (4 pts sur 12).
