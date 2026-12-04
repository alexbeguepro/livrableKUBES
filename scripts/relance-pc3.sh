#!/usr/bin/env bash
# Relance l'environnement du PC3 après un redémarrage du Mac.
# Prérequis : Docker Desktop lancé (icône de la baleine fixe dans la barre de menus).
# Usage : bash relance-pc3.sh

set -uo pipefail
ok() { echo "  [OK]  $*"; }
ko() { echo "  [KO]  $*"; KO=1; }
KO=0
IP_ATTENDUE="192.168.252.2"
HERE="$(cd "$(dirname "$0")" && pwd)"

echo "=== 1/3 Docker ==="
if docker info >/dev/null 2>&1; then ok "Docker répond"; else ko "Docker ne répond pas : lance Docker Desktop, attends 30 s, puis relance ce script"; exit 1; fi

echo "=== 2/3 Kubernetes (Kind) ==="
if kind get clusters 2>/dev/null | grep -qx pc3; then
  kubectl config use-context kind-pc3 >/dev/null
  kubectl wait --for=condition=Ready nodes --all --timeout=120s >/dev/null 2>&1 && ok "3 nœuds prêts" || ko "nœuds pas prêts"
  kubectl -n pc3 rollout status deployment/catalogue --timeout=120s >/dev/null 2>&1 && ok "app déployée" || ko "app pas prête"
  sleep 2
  curl -fsS http://localhost:8080/health >/dev/null 2>&1 && ok "app sur http://localhost:8080" || ko "app injoignable sur le port 8080 : lance « bash setup-pc3.sh kind » pour recréer le cluster"
else
  ko "cluster pc3 absent : lance « bash setup-pc3.sh kind » pour le recréer"
fi

echo "=== 3/3 Coolify (VM Multipass) ==="
multipass start coolify >/dev/null 2>&1
IP=$(multipass info coolify 2>/dev/null | awk '/IPv4/{print $2; exit}')
if [ -z "$IP" ]; then ko "VM coolify introuvable"; else
  [ "$IP" = "$IP_ATTENDUE" ] && ok "VM démarrée sur $IP" || ko "l'IP a changé ($IP au lieu de $IP_ATTENDUE) : mets à jour l'URL dans Coolify (Settings) et le domaine de l'app"
  echo "  Coolify met environ une minute à démarrer..."
  for i in $(seq 1 24); do curl -fsS -o /dev/null "http://$IP:8000" 2>/dev/null && break; sleep 5; done
  curl -fsS -o /dev/null "http://$IP:8000" 2>/dev/null && ok "Coolify sur http://$IP:8000" || ko "Coolify ne répond pas encore : réessaie dans une minute"
  curl -fsS -o /dev/null "http://pme-catalogue.$IP.sslip.io" 2>/dev/null && ok "app sur http://pme-catalogue.$IP.sslip.io" || ko "app Coolify injoignable : dans Coolify, ouvre l'app et clique sur Restart"
fi

echo
[ "$KO" = 0 ] && echo "##### Tout est relancé #####" || echo "##### Relancé avec des points à vérifier : voir les lignes [KO] #####"
