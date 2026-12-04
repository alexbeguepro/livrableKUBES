# Guide — cluster Kubernetes local avec Kind

Objectif de la phase 1 : **chacun des trois a un cluster Kind qui tourne et y déploie l'app fil rouge.** Responsable : Romain.
Durée estimée : 30 à 45 minutes par poste.

Kind (« Kubernetes in Docker ») crée un vrai cluster Kubernetes dont chaque nœud est un conteneur Docker. C'est ce qui permettra de montrer le control plane et les workers pendant la démo.

## 1. Installer les outils

Il faut Docker, `kind` et `kubectl`.

| Poste | Docker | kind et kubectl |
|---|---|---|
| macOS | Docker Desktop ou OrbStack | `brew install kind kubectl` |
| Linux (Ubuntu) | Docker Engine (`sudo apt install docker.io`, puis ajouter son utilisateur au groupe `docker`) | binaires indiqués dans le [guide officiel de Kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation) |
| Windows | Docker Desktop avec WSL 2 | `winget install Kubernetes.kind` et `winget install Kubernetes.kubectl` |

Vérifier :

```bash
docker version && kind version && kubectl version --client
```

## 2. Créer le cluster (1 control plane + 2 workers)

Depuis le dossier de l'app fil rouge :

```bash
kind create cluster --config deploy/kind-config.yaml
kubectl get nodes          # 3 nœuds : pc3-control-plane, pc3-worker, pc3-worker2
```

## 3. Construire l'image et la charger dans le cluster

```bash
docker build -t pme-catalogue:0.1.0 .
kind load docker-image pme-catalogue:0.1.0 --name pc3
```

## 4. Déployer

```bash
kubectl apply -f deploy/k8s/namespace.yaml
kubectl apply -f deploy/k8s/
kubectl -n pc3 get pods -o wide   # 2 pods, normalement sur deux workers différents
```

Ouvrir http://localhost:8080 : la page affiche « déployée sur Kubernetes (Kind) ».

## 5. Les trois gestes à savoir refaire en démo

Ils illustrent ce que Kubernetes apporte par rapport à Coolify.

```bash
# Auto-réparation : supprimer un pod, Kubernetes le recrée
kubectl -n pc3 delete pod -l app=catalogue --wait=false && kubectl -n pc3 get pods -w

# Montée en charge : passer de 2 à 4 réplicas
kubectl -n pc3 scale deployment catalogue --replicas=4

# Nouvelle version puis retour arrière
kubectl -n pc3 set image deployment/catalogue catalogue=pme-catalogue:0.2.0
kubectl -n pc3 rollout undo deployment/catalogue
```

Pour `0.2.0`, construire et charger une image avec ce tag (étape 3) en changeant `APP_VERSION`.

## 6. Nettoyer

```bash
kind delete cluster --name pc3
```

## Si ça bloque

- `kind create cluster` échoue : Docker n'est pas démarré, ou il n'a pas assez de mémoire (prévoir 4 Go pour Docker).
- Pods en `ErrImagePull` : l'image n'a pas été chargée avec `kind load` (étape 3), ou son tag ne correspond pas à celui du Deployment.
- Port 8080 déjà pris : changer `hostPort` dans `deploy/kind-config.yaml`, puis recréer le cluster.
