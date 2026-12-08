# ADR-0001 : GitHub Actions aujourd'hui, GitLab CI quand le projet grandit ; Coolify puis Kubernetes

- **Statut** : accepté (validé par Alex, Loris et Romain)
- **Date** : 8 décembre 2026 (proposé le 7 décembre)

## Contexte

La Petite Maison de l'Épouvante veut livrer son application plus souvent, sans intervention manuelle et sans baisser le niveau de sécurité. L'équipe compte trois personnes et l'entreprise prévoit de grandir.

Nous avons comparé, sur la même application et les mêmes étapes, deux outils de CI/CD (GitHub Actions, GitLab CI) et deux plateformes d'exécution (Kubernetes avec Kind, Coolify). Les mesures sont dans le dépôt de documentation `livrableKUBES` : `docs/05-ci-cd/comparaison-github-actions-gitlab-ci.md` et `docs/04-plateformes/grille-comparaison-coolify-kubernetes.md`.

## Décision

1. **Les deux pipelines sont maintenus** et doivent rester verts à chaque push : `.github/workflows/ci-cd.yml` et `.gitlab-ci.yml` font les mêmes contrôles (qualité, tests, secrets, analyse du code, dépendances, image).
2. **GitHub Actions porte aujourd'hui le déploiement** : test sur un cluster Kubernetes éphémère (Kind), puis mise en ligne sur Coolify via un runner auto-hébergé.
3. **GitLab CI, auto-hébergé, est la cible quand le projet grandit.** La bascule se fait quand l'un de ces signaux apparaît :
   - un client ou la réglementation exige que les données restent en Europe ;
   - l'équipe dépasse quelques développeurs et compte un administrateur capable d'exploiter un serveur ;
   - le coût des licences ou des minutes de CI par personne dépasse celui d'un serveur.
4. ~~Coolify héberge la V1 ; Kubernetes est la cible.~~ **Remplacé par l'ADR-0003** : un DevOps est recruté et Kubernetes est utilisé dès la V1 ; Coolify reste l'environnement de démonstration et de recette légère.

## Raisons

- **GitHub Actions maintenant** : gratuit pour notre usage, rien à héberger, connu de tous les développeurs, et seul des deux à déployer aujourd'hui sur Kubernetes et Coolify.
- **GitLab quand on grandit** :
  - **coût** : GitLab CE auto-hébergé est gratuit quel que soit le nombre d'utilisateurs ; on paie un serveur, pas une licence par personne (GitLab.com gratuit est limité à 5 utilisateurs) ;
  - **souveraineté** : hébergé chez un fournisseur européen (Scaleway, OVHcloud), il échappe au CLOUD Act américain, ce qu'aucune offre GitHub ne permet ;
  - **plateforme unique** : code, pipelines, registre d'images, tickets et sécurité dans un seul outil, avec une seule gestion des droits ;
  - **sécurité intégrée** : analyse du code et détection de secrets activées en deux lignes, constatées dans notre pipeline.
- **Coolify puis Kubernetes** : mesuré le 8 décembre, Coolify déploie sans coupure et tient près de 10 000 requêtes par seconde avec une instance ; Kubernetes passe de 2 à 6 instances en quelques secondes et absorbe une panne sans perdre de requête.

## Conséquences

- **Positives** : un `git push` suffit pour tester, sécuriser et déployer ; la bascule vers GitLab ne demande aucune réécriture puisque la chaîne y tourne déjà.
- **Négatives** : deux fichiers de pipeline à maintenir en parallèle ; tant que GitHub porte le déploiement, le code est hébergé aux États-Unis ; GitLab auto-hébergé demandera d'exploiter un serveur (mises à jour, sauvegardes, sécurité).
- **À revoir si** : l'un des signaux de bascule ci-dessus apparaît, ou la charge dépasse ce qu'un serveur Coolify peut absorber.
