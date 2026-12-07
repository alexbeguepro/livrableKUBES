# ADR-0002 : Lefthook et Biome pour la qualité du code avant commit

- **Statut** : accepté
- **Date** : 7 décembre 2026

## Contexte

Jusqu'ici, les erreurs de qualité et les secrets n'étaient détectés que dans le pipeline, plusieurs minutes après le push. Le 7 décembre, un jeton d'API a circulé en clair hors du coffre de secrets : il a fallu le révoquer. L'équipe veut détecter ces problèmes **sur le poste**, avant même le commit, sans alourdir le travail de chacun.

Options étudiées :

| Rôle | Options | Retenu |
|---|---|---|
| Lancer des vérifications au commit | Husky + lint-staged, **Lefthook**, pre-commit (Python) | Lefthook |
| Analyser et mettre en forme le code | ESLint + Prettier, **Biome**, Oxlint | Biome |

## Décision

- **Lefthook** (`lefthook.yml`) : au commit, Biome sur les fichiers modifiés et Gitleaks sur les fichiers ajoutés, en parallèle ; au push, `npm test`.
- **Biome** (`biome.json`) : règles recommandées, style aligné sur le code existant (apostrophes simples, points-virgules, 2 espaces, 120 caractères).
- **Les mêmes contrôles dans les pipelines** : `npx biome ci .` dans GitHub Actions et GitLab CI. Un hook peut être contourné (`--no-verify`), le pipeline non.

## Raisons

- Biome remplace deux outils (ESLint et Prettier) par un seul, avec une seule configuration : adapté à une équipe de trois.
- Biome n'a pas de règles de sécurité, mais ce manque est couvert : Semgrep (règles OWASP) tourne déjà dans le pipeline.
- Lefthook lance n'importe quel outil, dont Gitleaks qui n'est pas un outil Node, dans un seul fichier, et en parallèle.
- Le framework pre-commit aurait demandé Python sur chaque poste, une dépendance de plus pour une équipe JavaScript.

## Conséquences

- **Positives** : un secret ou un bug évident est bloqué en moins d'une seconde, sur le poste ; le style du code ne se discute plus en revue.
- **Négatives** : chaque développeur doit installer Gitleaks et lancer `npx lefthook install` une fois ; Biome a moins de plugins qu'ESLint.
- **Vérifié le 7 décembre** : sur un dépôt de test, un faux jeton GitHub a été refusé au commit par Gitleaks, une réaffectation de constante (`noConstAssign`) a été refusée par Biome, et un fichier mal mis en forme a été corrigé automatiquement.
- **À revoir si** : l'application passe à un framework qui exige des plugins ESLint spécifiques (React, Vue…).
