# Types de tests dans le pipeline

Critère de la grille (2 points) : les types de tests sont placés dans le pipeline et reliés aux exigences de qualité, **sans présenter les outils**. Les outils sont dans les fichiers de pipeline ; à l’oral, on parle des types.

## Où se place chaque type de test

| Étape du pipeline | Type de test | Attribut qualité vérifié | Bloquant ? | En place |
|---|---|---|---|---|
| 0. Sur le poste, au commit | Qualité du code, recherche de secrets | Maintenabilité, sécurité | Oui (commit refusé) | Oui |
| 0. Sur le poste, au push | Tests unitaires et d’intégration | Fiabilité | Oui (push refusé) | Oui |
| 1. À chaque push | Tests unitaires (dont le routage des événements sur les deux brokers) | Maintenabilité | Oui | Oui |
| 1. À chaque push | Tests d’intégration de l’API | Fiabilité | Oui | Oui |
| 1. À chaque push | Recherche de secrets dans le code | Sécurité | Oui | Oui |
| 1. À chaque push | Analyse statique du code | Sécurité | Oui | Oui |
| 1. À chaque push | Analyse des dépendances vulnérables | Sécurité | Oui (gravité haute) | Oui |
| 2. Après la construction | Scan de l’image | Sécurité | Oui (gravité critique) | Oui |
| 3. Après le déploiement | Test de fumée : l’app répond, le catalogue s’affiche | Disponibilité | Oui | Oui (GitHub, sur Kind) |
| 3. Après le déploiement | Test de bout en bout : un objet proposé au troc déclenche la notification d’un membre intéressé, via le broker et le worker | Fiabilité, interopérabilité | Oui | Oui (GitHub, sur Kind) |
| 3. Après le déploiement | Tests d’accessibilité automatisés (critères WCAG 2.1 AA, base du RGAA) sur les 5 pages | Accessibilité (RGAA) | Oui, sur les violations certaines ; les cas douteux sont listés pour l’audit manuel | Oui (GitHub, sur Kind) |
| 3. Après le déploiement | Test de charge court : 10 utilisateurs simultanés, 10 s par adresse | Performance | Oui : aucune erreur et 97,5 % des réponses sous 1 s | Oui (GitHub, sur Kind) |
| 4. Avant une mise en production | Tests de charge complets (5 fois le trafic moyen, pic du festival) | Performance, disponibilité | Non, rapport | Sur l’environnement de recette |
| 4. Avant une mise en production | Tests de sécurité dynamiques | Sécurité | Non, rapport | À ajouter |
| Hors pipeline | Recette par la MOA, audit RGAA manuel, test d’intrusion | Utilisabilité, sécurité | — | Avant la mise en ligne |

## La logique à expliquer au jury

- **Du plus rapide au plus lent** : les tests qui prennent quelques secondes passent en premier, à chaque push. Ceux qui demandent un environnement déployé viennent après.
- **Un échec bloque la suite** : une image n’est jamais construite si les tests ou les analyses échouent, et jamais déployée si son scan trouve une faille critique.
- **Chaque test répond à un attribut qualité** défini en phase 1 : on teste ce qu’on a promis.
- **Ce qui ne s’automatise pas bien** (recette, audit RGAA complet, test d’intrusion) reste hors du pipeline, avant chaque mise en ligne importante.

## Résultats visibles dans chaque run

Le résumé du run GitHub Actions affiche le tableau de l’accessibilité (violations et cas à vérifier par page) et celui de la charge (requêtes par seconde, latence médiane et au 97,5e centile, erreurs).
