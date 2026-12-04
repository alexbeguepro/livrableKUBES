# Phase 2 · Démos CI/CD et déploiement (11 janvier → 16 février)

Point de contrôle : séance du **17 février**. Les deux démos doivent tourner de bout en bout.
À suivre pendant la phase : cours INFAL77 (supervision et observabilité, 11-12 janv.) et INFAL245 (transformation DevSecOps, 14-15 janv.), utiles pour le monitoring et la sécurité.

## Décision à prendre en premier

- [ ] **Où tourne Coolify pour la démo ?** Un petit serveur hébergé en Europe (GitHub peut le joindre, déploiement automatique possible) **ou** un runner GitHub Actions installé sur le Mac d’Alex (gratuit, mais tout dépend de ce poste). Sans l’un des deux, GitHub Actions ne peut pas déclencher le déploiement sur notre Coolify local.

## Démo 1 · GitHub Actions contre GitLab CI (Alex, avec Romain)

- [ ] Pipeline GitHub Actions : installation, tests, analyse statique, analyse des dépendances, construction et scan de l’image (Alex)
- [ ] Publication de l’image et déploiement sur `main` (Alex)
- [ ] Le même pipeline sous GitLab CI (Alex, Romain)
- [ ] Types de tests placés dans le pipeline et reliés aux attributs qualité (Alex)
- [ ] Tableau forces / faiblesses / limites, avec ces critères en plus : **hébergement en Europe**, **sécurité intégrée**, **coût quand l’entreprise grandit** (Alex, Romain)

À garder en tête : GitHub stocke par défaut les données aux États-Unis, la résidence UE n’existe que dans l’offre Enterprise Cloud payante ; GitLab peut être auto-hébergé gratuitement en France et intègre SAST et détection de secrets dès l’offre gratuite. Si GitHub Actions reste le choix, il faut un plan de montée en charge (runners auto-hébergés, puis offre avec résidence UE).

## Démo 2 · Coolify contre Kubernetes (Loris, Romain)

- [ ] Déploiement de la même image sur Coolify (Loris) et sur Kind depuis le pipeline (Romain)
- [ ] Mesures pour la [grille de comparaison](../04-plateformes/grille-comparaison-coolify-kubernetes.md) : mise en route, nouvelle version, retour arrière, montée en charge, auto-réparation, haute dispo, sécurité, supervision, compétences, coût (Loris, Romain)
- [ ] Scénario de démo minuté : supprimer un pod en direct, monter à 4 réplicas, revenir à la version précédente (Romain) ; push puis redéploiement et retour arrière sur Coolify (Loris)

## Décisions

_(à compléter)_
