#!/usr/bin/env bash
# Installation et vérification de la phase 1 du PC3 sur un Mac.
# Usage :  bash setup-pc3.sh            (tout : docker, kind, coolify, git)
#          bash setup-pc3.sh docker     (une seule étape : docker | kind | coolify | git)
# Un journal complet est écrit dans setup-pc3.log, à côté du script.

set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
APP="${APP:-$HERE/03-app-fil-rouge}"
LOG="$HERE/setup-pc3.log"
ORG="pc3-petite-maison"
REPO="pme-catalogue"
IMAGE="pme-catalogue:0.1.0"
exec > >(tee -a "$LOG") 2>&1

ok()   { echo "  [OK]  $*"; }
ko()   { echo "  [KO]  $*"; FAILED=1; }
step() { echo; echo "=== $* ($(date '+%H:%M:%S')) ==="; }
FAILED=0

need_brew() {
  command -v brew >/dev/null || { ko "Homebrew absent : installe-le depuis https://brew.sh puis relance"; exit 1; }
}

do_docker() {
  step "1/4 Docker : construire et tester l'image"
  docker info >/dev/null 2>&1 || { ko "Docker ne répond pas : lance Docker Desktop puis relance"; return; }
  ok "Docker répond ($(docker version --format '{{.Server.Version}}'))"
  docker build -t "$IMAGE" "$APP" && ok "image $IMAGE construite" || { ko "échec du build"; return; }
  docker rm -f pc3-smoke >/dev/null 2>&1
  docker run -d --name pc3-smoke -p 3300:3000 -e PLATFORM="Docker local" "$IMAGE" >/dev/null
  sleep 3
  if curl -fsS http://localhost:3300/health; then echo; ok "le conteneur répond sur /health"; else ko "le conteneur ne répond pas"; docker logs pc3-smoke; fi
  docker rm -f pc3-smoke >/dev/null 2>&1
}

do_kind() {
  step "2/4 Kind : cluster Kubernetes local et déploiement"
  need_brew
  command -v kind >/dev/null || brew install kind
  command -v kubectl >/dev/null || brew install kubectl
  ok "kind $(kind version | awk '{print $2}') et kubectl présents"
  kind get clusters 2>/dev/null | grep -qx pc3 || kind create cluster --config "$APP/deploy/kind-config.yaml" || { ko "création du cluster impossible"; return; }
  kubectl get nodes
  kind load docker-image "$IMAGE" --name pc3 && ok "image chargée dans le cluster" || { ko "chargement de l'image impossible (lance d'abord l'étape docker)"; return; }
  kubectl apply -f "$APP/deploy/k8s/namespace.yaml"
  kubectl -n pc3 get secret rabbitmq >/dev/null 2>&1 || kubectl -n pc3 create secret generic rabbitmq \
    --from-literal=utilisateur=pme --from-literal=mot-de-passe="$(openssl rand -hex 16)"
  kubectl apply -f "$APP/deploy/k8s/"
  kubectl -n pc3 rollout status deployment/rabbitmq --timeout=240s
  # même tag d'image après une reconstruction : on force le redémarrage des pods
  kubectl -n pc3 rollout restart deployment/catalogue deployment/worker
  if kubectl -n pc3 rollout status deployment/catalogue --timeout=240s && kubectl -n pc3 rollout status deployment/worker --timeout=120s; then
    kubectl -n pc3 get pods -o wide
    sleep 2
    if curl -fsS http://localhost:8080/health; then echo; ok "app joignable sur http://localhost:8080"; else ko "app non joignable sur le port 8080"; fi
  else
    ko "le déploiement n'est pas prêt"; kubectl -n pc3 describe pods | tail -30
  fi
}

do_coolify() {
  step "3/4 Coolify : VM Ubuntu avec Multipass"
  need_brew
  command -v multipass >/dev/null || brew install --cask multipass
  command -v multipass >/dev/null || { ko "Multipass non installé"; return; }
  multipass info coolify >/dev/null 2>&1 || multipass launch 24.04 --name coolify --cpus 2 --memory 4G --disk 30G || { ko "création de la VM impossible"; return; }
  ok "VM coolify prête"
  if multipass exec coolify -- test -d /data/coolify; then
    ok "Coolify déjà installé"
  else
    multipass exec coolify -- sudo bash -c "curl -fsSL https://cdn.coollabs.io/coolify/install.sh | bash" || { ko "installation de Coolify échouée"; return; }
  fi
  IP=$(multipass info coolify | awk '/IPv4/{print $2; exit}')
  sleep 5
  if curl -fsS -o /dev/null "http://$IP:8000"; then ok "Coolify répond : http://$IP:8000 (crée le compte admin TOUT DE SUITE)"; else ko "Coolify ne répond pas encore sur http://$IP:8000 (attendre 1 à 2 minutes)"; fi
}

do_git() {
  step "4/4 Git : pousser l'app sur GitHub et GitLab"
  cd "$APP" || return
  [ -d .git ] || { git init -q -b main && ok "dépôt git créé"; }
  git add -A
  if git diff --cached --quiet; then
    ok "rien de nouveau à committer"
  else
    git commit -qm "Phase 1 : app fil rouge, Dockerfile, manifests Kind" && ok "commit créé" || { ko "commit impossible (configure git : git config --global user.name / user.email)"; return; }
  fi
  git remote get-url github >/dev/null 2>&1 || git remote add github "https://github.com/$ORG/$REPO.git"
  git remote get-url gitlab >/dev/null 2>&1 || git remote add gitlab "https://gitlab.com/$ORG/$REPO.git"
  git push -u github main && ok "poussé sur GitHub" || ko "push GitHub refusé (dépôt absent ou identifiants à saisir)"
  git push -u gitlab main && ok "poussé sur GitLab" || ko "push GitLab refusé (dépôt absent ou identifiants à saisir)"
}

echo "##### setup-pc3 lancé le $(date) sur $(uname -m) #####"
case "${1:-all}" in
  docker) do_docker ;;
  kind) do_kind ;;
  coolify) do_coolify ;;
  git) do_git ;;
  all) do_docker; do_kind; do_coolify; do_git ;;
  *) echo "Étape inconnue : $1"; exit 2 ;;
esac
echo
[ "$FAILED" = 0 ] && echo "##### Terminé sans erreur #####" || echo "##### Terminé AVEC des erreurs : voir les lignes [KO] #####"
