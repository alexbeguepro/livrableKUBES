# Captures de la phase 2 (CI/CD) pour l'oral d'avancement

Rangées dans l'ordre chronologique. Chaque ligne indique ce que montre la capture et ce qu'on peut en dire.

| Capture | Ce qu'elle montre | À dire à l'oral |
|---|---|---|
| `01-gitlab-construction-image-echec-chmod.png` | Pipeline GitLab #3164449758 : stage `test` vert (tests, dépendances, secrets, SAST Semgrep), `construction-image` en échec, `scan-image` sauté | Le Docker des runners GitLab est plus ancien que celui de GitHub : il refuse les droits de fichiers écrits en lettres (`--chmod=u=rwX,go=rX`). Corrigé en octal (`644` / `755`). Même Dockerfile, deux plateformes, deux comportements : c'est un vrai point de comparaison. |
| `02-github-actions-run4-vert.png` | Run GitHub Actions #4 en succès (3 min 25) : tests → sécurité du code → construction + scan Trivy + publication GHCR → déploiement Kind + test de fumée. Coolify volontairement sauté | Premier pipeline complet de bout en bout. Il a fallu 4 passages : actions figées sur leur empreinte (SHA), npm retiré de l'image (faille critique), image rattachée au dépôt pour pouvoir la publier. Le déploiement Coolify attend l'hébergement du serveur. |
| `03-gitlab-pipeline-vert.png` | Pipeline GitLab #3164472371 en succès (2 min 13) : tests, dépendances, détection de secrets, SAST Semgrep → construction de l'image → scan Trivy | Même code, même Dockerfile, deux plateformes vertes. GitLab apporte SAST et détection de secrets « clé en main » par simple `include` ; sur GitHub, on les a assemblés nous-mêmes (Gitleaks, Semgrep, Trivy). |
