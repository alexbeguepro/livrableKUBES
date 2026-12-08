# Grille de comparaison Coolify / Kubernetes — démo 2

Chaque case est remplie **à partir de ce qu'on a mesuré en déployant l'app fil rouge**, pas de ce qu'on a lu.
Mesures du 8 décembre 2026, faites avec `scripts/mesures-demo2.sh` (dépôt `pme-catalogue`), 3 essais par mesure. Fichiers bruts : `mesures/`.

**Conditions** : un seul poste (Apple M5, 16 Go). Kubernetes = Kind, 1 control plane + 2 workers, 2 réplicas plafonnés à 0,25 CPU chacun. Coolify v4.7 = VM Multipass Ubuntu 24.04, 2 CPU, 4 Go, une instance de l'app sans plafond CPU. La disponibilité est testée par une requête `/health` toutes les 0,2 s pendant chaque opération.

## Ce que les mesures ont fait découvrir (et qu'on a corrigé)

| Défaut constaté au 1er passage | Cause | Correctif | Après correctif |
|---|---|---|---|
| Kubernetes : **1,2 à 2,7 s de coupure** à chaque déploiement ou retour arrière | L'app ferme ses connexions dès qu'elle reçoit l'ordre d'arrêt, avant que Kubernetes l'ait retirée de la répartition | Pause de 5 s avant l'arrêt (`preStop`) dans `deploy/k8s/deployment.yaml` | **0 requête perdue** |
| Coolify : **30,4 s de coupure** après chaque plantage de l'app | Le proxy de Coolify n'envoie de trafic qu'à un conteneur déclaré sain, et notre `HEALTHCHECK` ne vérifiait que toutes les 30 s | Vérification chaque seconde pendant le démarrage (`--start-interval=1s`) dans le `Dockerfile` | **2,2 s** de coupure |
| Coolify : déploiements en échec le matin | L'horloge de la VM retardait de 16 min après la mise en veille du Mac ; GitHub refuse alors l'authentification de Coolify | Resynchroniser l'heure de la VM au réveil (ajouté au guide de rallumage) | Déploiements réussis |

## La grille

| Critère | Coolify | Kubernetes (Kind) | Ce que ça implique pour la Petite Maison |
|---|---|---|---|
| **Mise en route** | VM + script d'installation + configuration par l'interface (source GitHub, domaine, santé). Aucun fichier de configuration à écrire. Plusieurs blocages d'installation (erreur 429, adresse de l'instance, clés de déploiement refusées) | Kind + 4 fichiers YAML (environ 75 lignes) à écrire et comprendre (Deployment, Service, Namespace, cluster). Guide estimé à 30–45 min par poste. Peu de blocages | Coolify est plus accessible à une équipe sans expertise ; Kubernetes demande d'apprendre ses objets, mais tout est décrit dans des fichiers versionnés |
| **Déployer une nouvelle version** | **78 s** en moyenne (75,9 à 80,0 s), build depuis Git compris. **0 coupure** (0/1 005 requêtes en échec) | **14 s** build compris, **2,2 à 2,5 s** pour le seul remplacement des pods. **0 coupure** après correctif | Les deux livrent sans interruption. Kubernetes est 5 fois plus rapide ici, mais l'image est construite sur le poste ; Coolify reconstruit depuis Git à chaque fois |
| **Revenir à la version précédente** | Possible depuis l'onglet *Rollback* (images précédentes conservées) ; non chronométré | **2,0 s** (`kubectl rollout undo`), **0 coupure** après correctif | Les deux savent revenir en arrière ; Kubernetes le fait en une commande scriptable |
| **Auto-réparation (l'app plante)** | Conteneur redémarré automatiquement : **2,2 s** de coupure après correctif (30,4 s avant) | Pod redémarré, et l'autre pod répond pendant ce temps : **0 requête perdue** | Avec une seule instance, Coolify a forcément une coupure, courte ; Kubernetes l'absorbe grâce à la deuxième instance |
| **Monter en charge (plusieurs instances)** | Une instance par serveur. Plusieurs instances = plusieurs serveurs reliés à Coolify + un répartiteur de charge externe à fournir soi-même (non testé) | **2 → 6 instances en 1,3 à 5,7 s**, une commande. Débit : **4 854 req/s** à 2 instances, **12 778 req/s** à 6 | Pour les pics du festival ou la V3 vidéo, Kubernetes monte en charge en secondes ; Coolify demande d'ajouter des serveurs |
| **Tenue en charge à instance unique** | **9 941 req/s**, latence moyenne 5 ms, p99 11 ms, 0 erreur | (voir ligne précédente) | À l'échelle de la V1, une seule instance Coolify suffit largement. Comparaison biaisée : le conteneur Coolify n'a pas de plafond CPU, les pods si (0,25 CPU chacun) |
| **Répartition sur plusieurs serveurs / haute disponibilité** | Pas de bascule automatique entre serveurs : il faut un répartiteur externe et des contrôles de santé | Les pods sont répartis sur les deux workers ; un nœud qui tombe voit ses pods recréés ailleurs (non chronométré) | La haute disponibilité de la vente en ligne est native avec Kubernetes, à construire soi-même avec Coolify |
| **Consommation de ressources au repos** | VM : **0,9 Go** utilisés, dont **76 Mo pour l'app** et ~720 Mo pour Coolify lui-même (interface, base, proxy, Redis) | Cluster Kind : **2,1 Go** pour 3 nœuds (1,17 Go pour le control plane seul) | Coolify est plus léger sur un petit serveur ; Kubernetes paie un coût fixe de pilotage, rentabilisé quand il y a beaucoup d'applications |
| **Sécurité : isolation, secrets, droits** | Variables et secrets dans l'interface ; jetons d'API avec permissions (deploy, read) ; conteneur non root via notre Dockerfile | Contexte de sécurité déclaré dans le YAML : non root, système de fichiers en lecture seule, capacités retirées, limites CPU et mémoire | Kubernetes permet de déclarer et d'auditer la sécurité dans des fichiers ; Coolify la règle par l'interface |
| **Supervision : journaux, métriques, alertes** | Journaux de build et d'exécution dans l'interface, notifications (e-mail, Discord…) | `kubectl logs`, événements ; métriques et alertes à ajouter (metrics-server, Prometheus) | Coolify donne une supervision de base immédiate ; Kubernetes demande d'outiller, mais va plus loin |
| **Compétences nécessaires** | Docker et notions réseau ; l'interface guide le reste | Objets Kubernetes, `kubectl`, YAML, réseau du cluster | Coolify : opérable par l'équipe actuelle ; Kubernetes : formation ou recrutement |
| **Coût (serveurs + temps humain)** | Un petit serveur suffit ; peu de temps d'exploitation, mais des incidents propres à l'outil (horloge, changement d'API en v4.2) | Plusieurs nœuds, ou Kubernetes managé payant ; plus de temps d'apprentissage et d'exploitation | Coolify est le moins cher au démarrage ; Kubernetes devient rentable avec la charge et le nombre de services |
| **Limites constatées** | Une seule instance par serveur ; dépend d'une horloge juste pour parler à GitHub ; API changée en v4.2 (GET → POST) | Plus lourd au repos ; demande des réglages fins pour être sans coupure (`preStop`) | Aucune limite bloquante pour la V1 sur Coolify ; pour la V3 et le festival, les limites de Coolify deviennent gênantes |

## Conclusion

Les mesures confirment notre hypothèse de départ, en la précisant :

- **Pour la V1 (vente en ligne, petite équipe)** : **Coolify** suffit. Il déploie sans coupure, encaisse près de 10 000 requêtes par seconde avec une seule instance, consomme moins de 1 Go, et l'équipe l'exploite sans formation.
- **Quand la charge le justifie** (pics du festival, diffusion vidéo de la V3, haute disponibilité de la vente) : **Kubernetes**. Il passe de 2 à 6 instances en quelques secondes, triple le débit et absorbe la panne d'une instance sans perdre une requête.
- **Le passage de l'un à l'autre est prêt** : c'est la même image Docker, déjà testée sur Kubernetes à chaque push par le pipeline.

À l'oral : *« On a mesuré, on a trouvé deux défauts de coupure, on les a corrigés et remesurés. Résultat : zéro coupure au déploiement sur les deux plateformes. »*

## Pour refaire ces mesures

```bash
bash scripts/mesures-demo2.sh tout
```
Prérequis : Kind et la VM Coolify allumés, l'heure de la VM synchronisée, un jeton Coolify avec les droits read et deploy.
