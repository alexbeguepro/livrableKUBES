# Architecture interne de l’environnement managé (Kubernetes)

Critère de la grille (2 pts) : « l’architecture interne de l’environnement managé est schématisée et présente les composants / services clés techniques. L’explication du schéma permet de comprendre le fonctionnement de cet environnement. »

![Orchestrateur Kubernetes](orchestrateur-kubernetes.png)

Schéma fait maison : [`orchestrateur-kubernetes.drawio`](orchestrateur-kubernetes.drawio) (modifiable dans app.diagrams.net), aperçus SVG et PNG.

## L’idée en une phrase

On ne dit pas à Kubernetes **quoi faire**, on lui décrit **l’état voulu** (« 2 pods site, 1 worker, 1 RabbitMQ ») ; ses composants comparent en permanence cet état à la réalité et corrigent l’écart.

## Le control plane : le cerveau, géré par l’hébergeur

Avec un Kubernetes **managé** (Scaleway Kapsule ou OVHcloud MKS, ADR-0003), ces composants sont fournis, redondés, sauvegardés et mis à jour par l’hébergeur. On ne les voit pas comme des machines : on ne parle qu’à l’API.

| Composant | Rôle | Dans notre démo |
|---|---|---|
| **API server** | Porte d’entrée unique : tout passe par lui (pipeline, DevOps, autres composants). Il authentifie, vérifie les droits, valide puis enregistre | `kubectl apply -f deploy/k8s/` dans le pipeline |
| **etcd** | Base clé-valeur répliquée : la mémoire du cluster, état voulu et état réel. Le perdre, c’est perdre le cluster : l’hébergeur le sauvegarde | Contient nos Deployments, Services, le secret `rabbitmq` |
| **Scheduler** | Choisit le nœud de chaque nouveau pod selon la place libre (CPU, mémoire) et les contraintes | Place les pods site sur des nœuds différents |
| **Controller manager** | Boucles de contrôle : si 2 pods sont voulus et 1 existe, il en demande un autre ; il surveille aussi les nœuds | Recrée un pod supprimé en démo 2 |
| **Cloud controller manager** | Fait le lien avec l’hébergeur : crée le répartiteur de charge public, les disques | Inexistant sur Kind, essentiel en managé |

## Les nœuds : les bras, gérés par notre DevOps

Des machines virtuelles louées ; on choisit leur nombre et leur taille, l’hébergeur les répare automatiquement.

| Composant | Rôle |
|---|---|
| **kubelet** | Agent sur chaque nœud : reçoit de l’API les pods à lancer, les démarre via le runtime, exécute les **sondes** (`startupProbe`, `readinessProbe`, `livenessProbe`) et redémarre un conteneur qui plante |
| **kube-proxy** | Programme les règles réseau du nœud pour qu’une adresse de **Service** atteigne l’un des pods prêts |
| **Runtime de conteneurs** | Télécharge l’image et fait tourner les conteneurs (containerd) |
| **Pods** | Nos briques : site (2 répliques), worker, RabbitMQ (ADR-0003) |

Autour : l’**Ingress** (entrée HTTPS), le **Service** (adresse stable qui répartit entre les pods prêts), les **Secrets** (mot de passe RabbitMQ, jamais dans le code), les **volumes persistants** (files RabbitMQ).

## Qui gère quoi

| L’hébergeur | Notre DevOps (ADR-0003) |
|---|---|
| Control plane, etcd et sa sauvegarde | Nombre et taille des nœuds, autoscaling |
| Mises à jour de Kubernetes | Manifestes, sondes, limites CPU/mémoire |
| Machines, réseau physique, réparation des nœuds | Secrets, règles réseau entre pods, droits d’accès |
| Disponibilité de l’API (engagement de service) | Supervision, alertes, sauvegarde des données applicatives |

C’est ce partage qui rend Kubernetes réaliste pour une petite équipe : la partie la plus difficile à exploiter (control plane, etcd) est sous-traitée ; il reste un métier, celui du DevOps recruté.

## Scénario à raconter à l’oral : le nœud 1 tombe en panne

1. Le kubelet du nœud 1 ne donne plus signe de vie : au bout de 40 s, le controller manager marque le nœud indisponible et ses pods « non prêts ».
2. Le Service retire aussitôt ces pods de la répartition : les requêtes vont au pod site du nœud 2.
3. Après le délai de tolérance (5 min par défaut, réglable), le controller manager recrée dans etcd les pods manquants.
4. Le scheduler leur choisit le nœud 3, qui a de la place ; son kubelet les démarre et les sondes vérifient qu’ils répondent.
5. Les pods prêts rejoignent le Service. Côté hébergeur, la réparation automatique remplace la machine du nœud 1.

Cas plus courant, montré en démo 2 : l’app plante. Le kubelet redémarre le conteneur sur place et l’autre réplique sert les requêtes : **aucune requête perdue** (grille [Coolify / Kubernetes](../04-plateformes/grille-comparaison-coolify-kubernetes.md)).

## Ce qu’on montre en direct (sur le Mac d’Alex, cluster Kind à 3 nœuds)

```
kubectl get nodes
kubectl -n pc3 get pods -o wide
kubectl -n pc3 delete $(kubectl -n pc3 get pod -l app=catalogue -o name | head -1) --wait=false
kubectl -n pc3 get pods -w
kubectl -n pc3 scale deployment catalogue --replicas=6
```

Kind reproduit tous les composants du schéma (le control plane est un conteneur `pc3-control-plane`), sauf le cloud controller manager, propre à un hébergeur.
