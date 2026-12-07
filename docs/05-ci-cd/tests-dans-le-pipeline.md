# Types de tests dans le pipeline

Critère de la grille (2 points) : les types de tests sont placés dans le pipeline et reliés aux exigences de qualité, **sans présenter les outils**. Les outils sont dans les fichiers de pipeline ; à l’oral, on parle des types.

## Où se place chaque type de test

| Étape du pipeline | Type de test | Attribut qualité vérifié | Bloquant ? | En place |
|---|---|---|---|---|
| 1. À chaque push | Tests unitaires | Maintenabilité | Oui | Oui |
| 1. À chaque push | Tests d’intégration de l’API | Fiabilité | Oui | Oui |
| 1. À chaque push | Recherche de secrets dans le code | Sécurité | Oui | Oui |
| 1. À chaque push | Analyse statique du code | Sécurité | Oui | Oui |
| 1. À chaque push | Analyse des dépendances vulnérables | Sécurité | Oui (gravité haute) | Oui |
| 2. Après la construction | Scan de l’image | Sécurité | Oui (gravité critique) | Oui |
| 3. Après le déploiement | Test de fumée : l’app répond, le catalogue s’affiche | Disponibilité | Oui | Oui (GitHub, sur Kind) |
| 3. Après le déploiement | Tests d’accessibilité automatisés | Accessibilité (RGAA) | Non, rapport | À ajouter |
| 4. Avant une mise en production | Tests de charge (5 fois le trafic moyen) | Performance | Non, rapport | À ajouter |
| 4. Avant une mise en production | Tests de sécurité dynamiques | Sécurité | Non, rapport | À ajouter |
| Hors pipeline | Recette par la MOA, audit RGAA manuel, test d’intrusion | Utilisabilité, sécurité | — | Avant la mise en ligne |

## La logique à expliquer au jury

- **Du plus rapide au plus lent** : les tests qui prennent quelques secondes passent en premier, à chaque push. Ceux qui demandent un environnement déployé viennent après.
- **Un échec bloque la suite** : une image n’est jamais construite si les tests ou les analyses échouent, et jamais déployée si son scan trouve une faille critique.
- **Chaque test répond à un attribut qualité** défini en phase 1 : on teste ce qu’on a promis.
- **Ce qui ne s’automatise pas bien** (recette, audit RGAA complet, test d’intrusion) reste hors du pipeline, avant chaque mise en ligne importante.
