# Comparaison GitHub Actions / GitLab CI — démo 1

Les deux pipelines font la même chose sur le même code (`pme-catalogue`) : tests, analyses de sécurité, construction et scan de l’image, publication dans le registre, déploiement.
Fichiers : `.github/workflows/ci-cd.yml` et `.gitlab-ci.yml` dans le dépôt de l’app.

La grille est remplie **à partir de ce qu’on a observé en faisant tourner les deux pipelines le 7 décembre 2026**. Les tarifs ont été relevés le même jour sur les pages officielles ; ils changent souvent, à revérifier avant l’oral final.

| Critère | GitHub Actions | GitLab CI | Ce que ça implique pour la Petite Maison |
|---|---|---|---|
| Mise en route (premier pipeline vert) | Vert au **4ᵉ passage** (#4). Les 3 échecs venaient de nos analyses de sécurité, qui ont bloqué de vrais problèmes (actions non figées, faille critique dans npm), puis d’un droit de publication dans le registre | Vert au **5ᵉ passage**. 3 fichiers refusés avant tout lancement (mot réservé `image`, syntaxe `: ` dans une commande), puis Docker trop ancien sur les runners partagés (`--chmod` en lettres refusé) | Les deux se mettent en route en une demi-journée. GitHub a surtout échoué « pour de bonnes raisons » (sécurité) ; GitLab sur des détails de syntaxe et d’outillage |
| Durée d’un pipeline complet | **3 min 25** sans Coolify, **4 min 20** avec déploiement Coolify. Le déploiement Kind (cluster à 3 nœuds + test de fumée) pèse à lui seul 1 min 40 | **≈ 2 min** (1 min 56 à 2 min 18), mais sans déploiement Kubernetes ni Coolify | À périmètre égal (tests, sécurité, image, scan), les durées sont proches. L’écart vient des étapes de déploiement que seul GitHub exécute |
| Lisibilité du fichier de pipeline | ≈ 130 lignes, 5 jobs. Dépendances entre jobs explicites (`needs`), chaque action figée sur son empreinte : plus verbeux mais traçable | ≈ 80 lignes, 4 étapes + 2 modèles inclus (`include`). Plus court, mais une partie du comportement est cachée dans les modèles GitLab | GitLab est plus rapide à lire ; GitHub montre tout ce qui s’exécute, ce qui facilite l’audit de sécurité |
| Analyses de sécurité | Outils ajoutés à la main : Gitleaks (secrets), Semgrep (code, règles OWASP), `npm audit` (dépendances), Trivy (image). Tout est gratuit et bloquant | SAST (Semgrep) et détection de secrets fournis par GitLab en **2 lignes**. Scan d’image fait avec Trivy. Analyse de dépendances avancée réservée à l’offre payante | GitLab fait gagner du temps au démarrage ; GitHub demande plus de travail mais on choisit et maîtrise chaque outil |
| Déploiement sur Kubernetes dans la CI | **Fait** : cluster Kind créé dans le pipeline, app déployée, test de fumée `/health` et recherche produit | **Non fait** : demanderait Docker-in-Docker privilégié, coûteux en minutes sur les runners partagés | Seul GitHub permet aujourd’hui de valider l’app sur un vrai Kubernetes à chaque modification |
| Déploiement vers Coolify | **Fait** : runner auto-hébergé sur le Mac (étiquette `coolify`), appel de l’API Coolify en POST puis test de fumée sur l’app en ligne | Job écrit mais **inactif** : il faudrait installer aussi un runner GitLab sur le Mac | Le runner auto-hébergé fonctionne de la même façon sur les deux plateformes ; on ne l’a branché que sur l’outil retenu |
| Registre d’images | GHCR (`ghcr.io/pc3-petite-maison/pme-catalogue`). A demandé de rattacher l’image au dépôt (étiquette `org.opencontainers.image.source`) | Registre intégré au projet, aucune configuration | Avantage GitLab pour la simplicité ; aucun blocage durable côté GitHub |
| Hébergement en Europe | Données aux États-Unis par défaut ; résidence UE seulement en Enterprise Cloud payant | GitLab.com aux États-Unis, mais GitLab est **auto-hébergeable gratuitement** en France | Si la souveraineté des données devient une exigence (RGPD, clients), GitLab auto-hébergé est la porte de sortie la plus simple |
| Coût quand l’entreprise grandit | Offre gratuite des organisations : quota mensuel inclus pour les dépôts privés (de l’ordre de 2 000 min Linux), puis paiement à la minute. Depuis mars 2026, les minutes des runners auto-hébergés sont aussi décomptées (0,002 $/min). Nombre d’utilisateurs illimité | Offre gratuite : **400 minutes/mois** et **5 utilisateurs maximum** par groupe. Premium : 29 $/utilisateur/mois avec 10 000 minutes | À 3, les deux sont gratuits. À notre rythme (≈ 4 min par pipeline), 400 minutes GitLab s’épuisent vite ; et dès le 6ᵉ utilisateur, GitLab devient payant pour toute l’équipe |
| Limites constatées | Le runner auto-hébergé dépend du Mac allumé. Les actions externes doivent être figées et surveillées (risque de chaîne d’approvisionnement) | Runners partagés avec un Docker plus ancien. Fichier refusé avant exécution sans message très clair. Projet en essai Ultimate de 30 jours : certaines fonctions disparaîtront à la fin | Aucune limite bloquante d’un côté comme de l’autre pour la taille actuelle de l’entreprise |

**Choix retenu (à valider par le groupe)** : **GitHub Actions**, pour trois raisons observées :
1. c’est le seul des deux qui déploie et teste l’app sur Kubernetes **et** sur Coolify à chaque modification ;
2. l’offre gratuite tient plus longtemps quand l’équipe et le nombre de pipelines grandissent ;
3. chaque outil de sécurité est visible et choisi par nous, ce qui se défend bien devant un audit.

Contrepartie assumée : données hébergées aux États-Unis. Si la Petite Maison doit un jour garder ses données en Europe, la migration vers un GitLab auto-hébergé reste possible : nos étapes (Node, Docker, Trivy, Semgrep, Gitleaks, appel Coolify) n’utilisent rien de propre à GitHub, sauf la création du cluster Kind.

## Ce que les passages ont révélé (7 décembre)

| Passage | Outil | Résultat | Ce qu’on en retient |
|---|---|---|---|
| GitHub n°1 | Analyse statique | Bloqué : 6 actions désignées par une étiquette modifiable (`@v4`) | Une étiquette peut être déplacée vers du code malveillant : chaque action est maintenant figée sur l’empreinte de sa version |
| GitHub n°2 | Scan de l’image | Bloqué : faille critique dans npm, livré avec l’image Node | npm ne sert pas à l’exécution : il est retiré de l’image finale (moins de surface d’attaque) |
| GitHub n°3 | Publication GHCR | Refusée (`denied`) | L’image doit être rattachée au dépôt (étiquette `org.opencontainers.image.source`) pour que le pipeline ait le droit de la publier |
| GitLab n°1 à n°3 | — | Fichier refusé avant tout lancement | Un job nommé `image` entre en conflit avec un mot réservé ; une commande contenant `: ` était lue comme une clé YAML : ligne mise entre guillemets |
| GitLab n°4 | Construction de l’image | Échec : `--chmod=u=rwX,go=rX` refusé | Le Docker des runners GitLab est plus ancien : droits écrits en octal (`644` / `755`), même résultat |
| GitHub n°6 | Déploiement Coolify | Erreur 405 | Le runner du Mac joint bien Coolify, mais depuis la v4.2 l’API de déploiement n’accepte plus que POST : `curl -X POST` |
| GitHub n°7 | Pipeline complet | **Vert de bout en bout** | Un `git push` suffit : tests → sécurité → image → Kubernetes → Coolify, sans action manuelle |

À raconter à l’oral : le pipeline a bloqué deux fois sur des failles réelles, dont une dans **notre propre configuration**, avant que quoi que ce soit ne soit déployé. C’est la démarche DevSecOps en action.

Captures correspondantes : `captures/` (README avec ce qu’il faut dire pour chacune).
