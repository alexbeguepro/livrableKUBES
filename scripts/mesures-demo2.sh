#!/usr/bin/env bash
# Démo 2 — mesurer Coolify et Kubernetes (Kind) sur les mêmes critères.
# À lancer depuis la racine du dépôt pme-catalogue, sur le poste où tournent Kind et la VM Coolify.
#
#   bash scripts/mesures-demo2.sh tout          toutes les mesures (≈ 20 min)
#   bash scripts/mesures-demo2.sh deploiement   nouvelle version : durée et coupure de service
#   bash scripts/mesures-demo2.sh deploiement-coolify   la même mesure, sur Coolify seulement
#   bash scripts/mesures-demo2.sh retour        retour à la version précédente (Kubernetes)
#   bash scripts/mesures-demo2.sh panne         l'app plante : durée de coupure et de reprise
#   bash scripts/mesures-demo2.sh echelle       passer de 2 à 6 instances (Kubernetes)
#   bash scripts/mesures-demo2.sh charge        débit et latence sous 50 connexions simultanées
#   bash scripts/mesures-demo2.sh ressources    mémoire et processeur consommés
#   bash scripts/mesures-demo2.sh surveiller URL SECONDES   mesure la coupure pendant une action manuelle
#
# Chaque mesure est répétée REP fois (3 par défaut). Les résultats vont dans mesures/demo2-<date>.md.
# Le jeton Coolify est lu dans COOLIFY_TOKEN, sinon demandé sans être affiché ; il n'est jamais écrit.

set -u

REP="${REP:-3}"
NS=pc3
DEP=catalogue
CLUSTER=pc3
IMAGE=pme-catalogue:0.1.0
URL_K8S="${URL_K8S:-http://localhost:8080}"
COOLIFY_URL="${COOLIFY_URL:-http://192.168.252.2:8000}"
COOLIFY_APP_UUID="${COOLIFY_APP_UUID:-bsxjewoyhjzqpqx8fguzhnpt}"
URL_COOLIFY="${URL_COOLIFY:-http://pme-catalogue.192.168.252.2.sslip.io}"
VM=coolify

mkdir -p mesures
RES="mesures/demo2-$(date +%Y%m%d-%H%M).md"
TMP="$(mktemp -d)"
arreter_tout() { [ -f "$TMP/pids" ] && kill $(cat "$TMP/pids") 2>/dev/null; rm -rf "$TMP"; }
trap arreter_tout EXIT
trap 'exit 130' INT TERM

maintenant() { perl -MTime::HiRes=time -e 'printf "%.3f\n", time'; }
duree() { perl -e 'printf "%.1f\n", $ARGV[1] - $ARGV[0]' "$1" "$2"; }
note() { echo "$*" | tee -a "$RES"; }
info() { echo ">> $*"; }

# --- Surveillance de la disponibilité : une requête toutes les 0,2 s ---------------
surveiller_debut() {
  local url="$1" journal="$2"
  : > "$journal"
  (
    while :; do
      t=$(maintenant)
      if curl -fs -m 1 -o /dev/null "$url/health"; then echo "$t ok"; else echo "$t ko"; fi
      sleep 0.2
    done
  ) >> "$journal" 2>/dev/null &
  echo $! >> "$TMP/pids"
  echo $!
}
surveiller_fin() { kill "$1" 2>/dev/null; wait "$1" 2>/dev/null; }

# Résumé : requêtes en échec et plus longue coupure continue (en secondes)
analyser() {
  perl -e '
    my ($n,$ko,$debut,$max)=(0,0,undef,0);
    while(<>){ my($t,$s)=split; $n++;
      if($s eq "ko"){ $ko++; $debut//= $t; }
      else { if(defined $debut){ my $d=$t-$debut; $max=$d if $d>$max; undef $debut; } }
    }
    printf "%d/%d requêtes en échec, coupure la plus longue %.1f s\n",$ko,$n,$max;
  ' "$1"
}

attendre_ok() {
  local url="$1" limite="${2:-300}" debut
  debut=$(maintenant)
  while ! curl -fs -m 1 -o /dev/null "$url/health"; do
    sleep 0.2
    if [ "$(perl -e 'print int($ARGV[1]-$ARGV[0])' "$debut" "$(maintenant)")" -ge "$limite" ]; then return 1; fi
  done
}

verifier() {
  local manque=0
  for c in kubectl kind docker multipass curl perl; do
    command -v "$c" >/dev/null || { echo "Commande manquante : $c"; manque=1; }
  done
  [ -f deploy/k8s/deployment.yaml ] || { echo "Lance ce script depuis la racine du dépôt pme-catalogue."; manque=1; }
  [ $manque -eq 0 ] || exit 1
  curl -fs -m 3 -o /dev/null "$URL_K8S/health" || { echo "L'app Kubernetes ne répond pas sur $URL_K8S : rallume Docker et Kind."; exit 1; }
  curl -fs -m 3 -o /dev/null "$URL_COOLIFY/health" || { echo "L'app Coolify ne répond pas sur $URL_COOLIFY : lance multipass start coolify."; exit 1; }
}

entete() {
  if [ ! -s "$RES" ]; then
    {
      echo "# Démo 2 — mesures Coolify / Kubernetes ($(date '+%d/%m/%Y %H:%M'))"
      echo
      echo "Poste : $(sysctl -n machdep.cpu.brand_string 2>/dev/null || uname -m), $(( $(sysctl -n hw.memsize 2>/dev/null || echo 0) / 1073741824 )) Go de mémoire."
      echo "Kubernetes : Kind, 1 control plane + 2 workers, $(kubectl -n $NS get deploy $DEP -o jsonpath='{.spec.replicas}') réplicas. Coolify : VM Multipass ($(multipass info $VM 2>/dev/null | awk -F': *' '/^CPU\(s\)/{print $2}') CPU)."
      echo "Répétitions par mesure : $REP. Disponibilité testée par une requête /health toutes les 0,2 s."
      echo
    } >> "$RES"
  fi
}

jeton() {
  local essai code
  for essai in 1 2 3; do
    if [ -z "${COOLIFY_TOKEN:-}" ]; then
      printf "Jeton API Coolify (rien ne s'affiche) : "
      read -rs COOLIFY_TOKEN; echo
    fi
    code=$(curl -s -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $COOLIFY_TOKEN" "$COOLIFY_URL/api/v1/version")
    case "$code" in
      200|403) return 0 ;;
      401) echo "Jeton refusé par Coolify (401) : il est faux ou a été supprimé. Recommence."; COOLIFY_TOKEN="" ;;
      *) echo "Coolify ne répond pas correctement ($code) sur $COOLIFY_URL."; exit 1 ;;
    esac
  done
  echo "Trois jetons refusés : crée-en un nouveau dans Coolify (Keys & Tokens > API Tokens)."; exit 1
}

# --- 1. Nouvelle version ---------------------------------------------------------------
deploiement_k8s_rollout() {
  local v="mesure-$(date +%s)" debut fin sv
  sv=$(surveiller_debut "$URL_K8S" "$TMP/k8s-roll")
  debut=$(maintenant)
  kubectl -n $NS set env deployment/$DEP APP_VERSION="$v" >/dev/null
  kubectl -n $NS rollout status deployment/$DEP --timeout=300s >/dev/null
  fin=$(maintenant)
  sleep 2; surveiller_fin "$sv"
  echo "$(duree "$debut" "$fin") s, $(analyser "$TMP/k8s-roll")"
}

deploiement_k8s_complet() {
  local debut fin sv
  sv=$(surveiller_debut "$URL_K8S" "$TMP/k8s-full")
  debut=$(maintenant)
  docker build -q -t "$IMAGE" . >/dev/null
  kind load docker-image "$IMAGE" --name $CLUSTER >/dev/null 2>&1
  kubectl -n $NS set env deployment/$DEP APP_VERSION="complet-$(date +%s)" >/dev/null
  kubectl -n $NS rollout status deployment/$DEP --timeout=300s >/dev/null
  fin=$(maintenant)
  sleep 2; surveiller_fin "$sv"
  echo "$(duree "$debut" "$fin") s, $(analyser "$TMP/k8s-full")"
}

deploiement_coolify() {
  local debut fin sv rep dep statut code
  sv=$(surveiller_debut "$URL_COOLIFY" "$TMP/cool-dep")
  debut=$(maintenant)
  rep=$(curl -fsS -X POST -H "Authorization: Bearer $COOLIFY_TOKEN" \
        "$COOLIFY_URL/api/v1/deploy?uuid=$COOLIFY_APP_UUID&force=false") || { surveiller_fin "$sv"; echo "appel refusé"; return; }
  dep=$(printf '%s' "$rep" | perl -ne 'print $1 if /"deployment_uuid"\s*:\s*"([^"]+)"/')
  [ -n "$dep" ] || { surveiller_fin "$sv"; echo "réponse sans identifiant de déploiement"; return; }
  statut=""
  while :; do
    sleep 2
    code=$(curl -s -o "$TMP/statut.json" -w '%{http_code}' -H "Authorization: Bearer $COOLIFY_TOKEN" "$COOLIFY_URL/api/v1/deployments/$dep")
    if [ "$code" != "200" ]; then statut="illisible ($code)"; break; fi
    statut=$(perl -MJSON::PP -0777 -ne 'my $d=eval{decode_json($_)}; $d=$d->[0] if ref $d eq "ARRAY"; print $d->{status}//"" if ref $d eq "HASH"' "$TMP/statut.json")
    echo "$statut" >> "$TMP/statuts"
    case "$statut" in finished|failed|cancelled*) break ;; esac
    [ "$(perl -e 'print int($ARGV[1]-$ARGV[0])' "$debut" "$(maintenant)")" -ge 600 ] && { statut="trop long"; break; }
  done
  fin=$(maintenant)
  sleep 3; surveiller_fin "$sv"
  if [ "$statut" = "finished" ]; then
    echo "$(duree "$debut" "$fin") s, $(analyser "$TMP/cool-dep")"
  else
    echo "statut $statut (vus : $(sort -u "$TMP/statuts" 2>/dev/null | tr '\n' ' ')), lire la durée dans Coolify ; $(analyser "$TMP/cool-dep")"
  fi
}

mesure_deploiement_coolify() {
  jeton
  note "## 1 bis. Déployer une nouvelle version sur Coolify"
  note ""
  note "| Essai | Coolify (build depuis Git + déploiement) |"
  note "|---|---|"
  for i in $(seq 1 "$REP"); do
    info "Déploiement Coolify, essai $i/$REP"
    note "| $i | $(deploiement_coolify) |"
  done
  note ""
}

mesure_deploiement() {
  jeton
  note "## 1. Déployer une nouvelle version"
  note ""
  note "| Essai | Kubernetes, déploiement seul (image déjà construite) | Kubernetes, complet (build + chargement + déploiement) | Coolify (build depuis Git + déploiement) |"
  note "|---|---|---|---|"
  for i in $(seq 1 "$REP"); do
    info "Déploiement, essai $i/$REP"
    a=$(deploiement_k8s_rollout); b=$(deploiement_k8s_complet); c=$(deploiement_coolify)
    note "| $i | $a | $b | $c |"
  done
  note ""
}

# --- 2. Retour à la version précédente (Kubernetes) --------------------------------------
mesure_retour() {
  note "## 2. Revenir à la version précédente (Kubernetes)"
  note ""
  note "| Essai | kubectl rollout undo |"
  note "|---|---|"
  for i in $(seq 1 "$REP"); do
    info "Retour arrière, essai $i/$REP"
    kubectl -n $NS set env deployment/$DEP APP_VERSION="avant-retour-$i" >/dev/null
    kubectl -n $NS rollout status deployment/$DEP --timeout=300s >/dev/null
    sv=$(surveiller_debut "$URL_K8S" "$TMP/k8s-undo")
    debut=$(maintenant)
    kubectl -n $NS rollout undo deployment/$DEP >/dev/null
    kubectl -n $NS rollout status deployment/$DEP --timeout=300s >/dev/null
    fin=$(maintenant)
    sleep 2; surveiller_fin "$sv"
    note "| $i | $(duree "$debut" "$fin") s, $(analyser "$TMP/k8s-undo") |"
  done
  note ""
  note "Coolify : retour arrière à faire à la main (onglet Rollback de l'application), chronométré avec \`bash scripts/mesures-demo2.sh surveiller $URL_COOLIFY 180\`."
  note ""
}

# --- 3. Panne : le processus de l'app est tué brutalement --------------------------------
tuer_un_pod_k8s() {
  local noeud
  noeud=$(kubectl -n $NS get pods -l app=$DEP -o jsonpath='{.items[0].spec.nodeName}')
  docker exec "$noeud" sh -c 'for p in /proc/[0-9]*; do tr "\0" " " < $p/cmdline 2>/dev/null | grep -q "src/server.js" && kill -9 ${p#/proc/} && break; done'
}

tuer_coolify() {
  multipass exec $VM -- sudo sh -c '
    c=$(docker ps --format "{{.Names}}" | grep '"$COOLIFY_APP_UUID"' | head -1)
    [ -n "$c" ] && kill -9 $(docker inspect -f "{{.State.Pid}}" "$c")'
}

mesure_panne() {
  note "## 3. Reprise après une panne (processus de l'app tué)"
  note ""
  note "| Essai | Kubernetes (un pod sur deux tué) | Coolify (le conteneur unique tué) |"
  note "|---|---|---|"
  for i in $(seq 1 "$REP"); do
    info "Panne, essai $i/$REP"
    sv=$(surveiller_debut "$URL_K8S" "$TMP/k8s-panne"); sleep 2
    tuer_un_pod_k8s
    sleep 3
    kubectl -n $NS rollout status deployment/$DEP --timeout=120s >/dev/null
    sleep 15; surveiller_fin "$sv"
    a=$(analyser "$TMP/k8s-panne")
    sv=$(surveiller_debut "$URL_COOLIFY" "$TMP/cool-panne"); sleep 2
    tuer_coolify
    sleep 3
    attendre_ok "$URL_COOLIFY" 180 || true
    sleep 5; surveiller_fin "$sv"
    b=$(analyser "$TMP/cool-panne")
    note "| $i | $a | $b |"
    sleep 20
  done
  note ""
  note "Redémarrages comptés par Kubernetes : $(kubectl -n $NS get pods -l app=$DEP -o jsonpath='{range .items[*]}{.status.containerStatuses[0].restartCount} {end}')"
  note ""
}

# --- 4. Mise à l'échelle -------------------------------------------------------------------
mesure_echelle() {
  note "## 4. Mise à l'échelle (Kubernetes : de 2 à 6 instances)"
  note ""
  note "| Essai | 2 → 6 instances prêtes | 6 → 2 instances |"
  note "|---|---|---|"
  for i in $(seq 1 "$REP"); do
    info "Mise à l'échelle, essai $i/$REP"
    debut=$(maintenant)
    kubectl -n $NS scale deployment/$DEP --replicas=6 >/dev/null
    kubectl -n $NS rollout status deployment/$DEP --timeout=300s >/dev/null
    fin=$(maintenant); a=$(duree "$debut" "$fin")
    debut=$(maintenant)
    kubectl -n $NS scale deployment/$DEP --replicas=2 >/dev/null
    while [ "$(kubectl -n $NS get pods -l app=$DEP --no-headers 2>/dev/null | wc -l | tr -d ' ')" -gt 2 ]; do sleep 0.5; done
    fin=$(maintenant); b=$(duree "$debut" "$fin")
    note "| $i | $a s | $b s |"
  done
  note ""
  note "6 → 2 compte jusqu'à la disparition des pods arrêtés (pause de 5 s avant arrêt comprise si elle est configurée). Effet sur le débit : voir la section Charge. Coolify v4 : une instance par serveur ; plusieurs instances = plusieurs serveurs + un répartiteur de charge externe (non testé)."
  note ""
}

# --- 5. Charge -----------------------------------------------------------------------------
charge() {
  local url="$1" nom="$2"
  npx --yes autocannon -c 50 -d 15 -j "$url/api/products?search=orc" > "$TMP/$nom.json" 2>/dev/null
  perl -ne '
    $r=$1 if /"requests"\s*:\s*\{[^}]*"average"\s*:\s*([\d.]+)/;
    $l=$1 if /"latency"\s*:\s*\{[^}]*"average"\s*:\s*([\d.]+)/;
    $p=$1 if /"latency"\s*:\s*\{[^}]*"p99"\s*:\s*([\d.]+)/;
    $e=$1 if /"errors"\s*:\s*(\d+)/; $n=$1 if /"non2xx"\s*:\s*(\d+)/;
    END { printf "%.0f req/s, latence moy. %.0f ms, p99 %.0f ms, erreurs %d", $r,$l,$p,($e//0)+($n//0) }
  ' "$TMP/$nom.json"
}

mesure_charge() {
  command -v npx >/dev/null || { note "Charge : npx introuvable (installer Node.js)."; return; }
  note "## 5. Tenue en charge (50 connexions simultanées pendant 15 s, recherche « orc »)"
  note ""
  note "| Cible | Résultat |"
  note "|---|---|"
  info "Charge Coolify"
  note "| Coolify, 1 instance | $(charge "$URL_COOLIFY" cool) |"
  info "Charge Kubernetes, 2 instances"
  note "| Kubernetes, 2 instances | $(charge "$URL_K8S" k8s2) |"
  kubectl -n $NS scale deployment/$DEP --replicas=6 >/dev/null
  kubectl -n $NS rollout status deployment/$DEP --timeout=300s >/dev/null
  sleep 5
  info "Charge Kubernetes, 6 instances"
  note "| Kubernetes, 6 instances | $(charge "$URL_K8S" k8s6) |"
  kubectl -n $NS scale deployment/$DEP --replicas=2 >/dev/null
  note ""
  note "Limites : chaque pod Kubernetes est plafonné à 0,25 CPU ; le conteneur Coolify n'a pas de plafond (VM à $(multipass info $VM 2>/dev/null | awk -F': *' '/^CPU\(s\)/{print $2}') CPU). Tout tourne sur le même poste que l'outil de mesure."
  note ""
}

# --- 6. Ressources -------------------------------------------------------------------------
mesure_ressources() {
  note "## 6. Ressources consommées au repos"
  note ""
  note '```'
  note "Kubernetes (conteneurs Kind) :"
  docker stats --no-stream --format '{{.Name}}  CPU {{.CPUPerc}}  mémoire {{.MemUsage}}' ${CLUSTER}-control-plane ${CLUSTER}-worker ${CLUSTER}-worker2 2>&1 | tee -a "$RES"
  note ""
  note "VM Coolify :"
  multipass info $VM 2>&1 | grep -E 'Memory usage|Load|Disk usage|CPU' | tee -a "$RES"
  note ""
  note "Conteneurs dans la VM Coolify (Coolify lui-même + l'app) :"
  multipass exec $VM -- sudo docker stats --no-stream --format '{{.Name}}  CPU {{.CPUPerc}}  mémoire {{.MemUsage}}' 2>&1 | tee -a "$RES"
  note '```'
  note ""
}

# --- Surveillance pendant une action manuelle --------------------------------------------
surveiller_manuel() {
  local url="${1:?URL}" s="${2:-120}"
  echo "Surveillance de $url pendant $s s : fais l'action maintenant (ex. Rollback dans Coolify)."
  sv=$(surveiller_debut "$url" "$TMP/manuel"); sleep "$s"; surveiller_fin "$sv"
  note "Surveillance manuelle de $url pendant $s s : $(analyser "$TMP/manuel")"
}

case "${1:-}" in
  deploiement) verifier; entete; mesure_deploiement ;;
  deploiement-coolify) verifier; entete; mesure_deploiement_coolify ;;
  retour)      verifier; entete; mesure_retour ;;
  panne)       verifier; entete; mesure_panne ;;
  echelle)     verifier; entete; mesure_echelle ;;
  charge)      verifier; entete; mesure_charge ;;
  ressources)  verifier; entete; mesure_ressources ;;
  surveiller)  entete; surveiller_manuel "${2:-}" "${3:-120}" ;;
  tout)        verifier; entete; jeton; mesure_ressources; mesure_deploiement; mesure_retour; mesure_panne; mesure_echelle; mesure_charge ;;
  *) sed -n '2,16p' "$0"; exit 1 ;;
esac
echo
echo "Résultats : $RES"
