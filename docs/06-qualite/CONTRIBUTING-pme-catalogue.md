# Contribuer à pme-catalogue

Ce guide dit comment installer le projet, ce qui est vérifié automatiquement et comment écrire ses commits.
Il vaut pour Alex, Loris, Romain et toute personne qui rejoint l'équipe.

## 1. Installer le poste (une fois)

Prérequis : Node.js 22, Docker, Git, et Gitleaks (détection de secrets).

```bash
brew install gitleaks
git clone https://github.com/pc3-petite-maison/pme-catalogue.git
cd pme-catalogue
npm install
npx lefthook install
```

`npx lefthook install` branche les vérifications automatiques sur Git (voir §3). Sans cette commande, rien n'est vérifié avant le commit, mais le pipeline vérifie quand même tout.

## 2. Commandes utiles

| Commande | Ce qu'elle fait |
|---|---|
| `npm start` | Lance l'app sur http://localhost:3000 |
| `npm test` | Tous les tests (unitaires + intégration) |
| `npm run lint` | Vérifie la qualité et la mise en forme du code (Biome) |
| `npm run lint:fix` | Corrige automatiquement ce qui peut l'être |

## 3. Ce qui est vérifié, et quand

| Moment | Vérification | Outil | Si ça échoue |
|---|---|---|---|
| `git commit` | Mise en forme et règles de qualité sur les fichiers modifiés (corrigées automatiquement si possible) | Biome via Lefthook | Le commit est refusé ; lire le message, corriger, recommencer |
| `git commit` | Aucun secret (jeton, mot de passe, clé) dans les fichiers ajoutés | Gitleaks via Lefthook | Le commit est refusé ; retirer le secret et le **révoquer** s'il a circulé |
| `git push` | Tous les tests passent | `npm test` via Lefthook | Le push est refusé |
| Pipeline (chaque push) | Tout ce qui précède, plus Semgrep, `npm audit`, scan Trivy de l'image, déploiement Kind et Coolify | GitHub Actions | La modification n'est pas déployée |

Les hooks peuvent être contournés avec `--no-verify`. Ne le faites pas : le pipeline refera les mêmes contrôles et bloquera de toute façon.

## 4. Conventions

- **Branches** : `main` est toujours déployable. Travailler sur une branche (`feat/recherche-par-prix`, `fix/stock-negatif`), puis ouvrir une pull request.
- **Commits** : en français, à l'impératif, préfixés par le type de changement :
  `feat:` nouvelle fonctionnalité · `fix:` correction · `ci:` pipeline · `docs:` documentation · `test:` tests · `refactor:` réécriture sans changement de comportement.
  Exemple : `feat: filtrer le catalogue par catégorie`.
- **Secrets** : jamais dans le code ni dans un message. Ils vont dans *Settings → Secrets and variables → Actions* sur GitHub.
- **Décisions techniques** : toute décision qui engage le projet (outil, architecture, hébergement) est écrite dans `docs/adr/`, une page par décision.

## 5. Avant d'ouvrir une pull request

- [ ] `npm run lint` et `npm test` passent en local
- [ ] Les tests couvrent le changement
- [ ] Le README ou un ADR est mis à jour si le comportement ou un choix technique change
