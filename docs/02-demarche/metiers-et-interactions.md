# Métiers clés et interactions — petitemaisonepouvante.com

Version 2 (8 décembre 2026) : recrutement du DevOps décidé ([ADR-0003](../adr/0003-kubernetes-des-la-v1-et-architecture.md)).

## En une phrase

L'équipe IT réelle compte trois personnes (un architecte, deux développeurs) plus le technicien déjà en place. Plusieurs métiers sont donc **des rôles portés par la même personne**. Le contexte autorisant de nouvelles embauches, **un DevOps / SRE est recruté dès la V1** pour exploiter Kubernetes ; un référent sécurité viendra ensuite (prestataire ou recrutement).

## Les métiers

| Métier | Qui dans l'entreprise | Responsabilités principales |
|---|---|---|
| **MOA / Product Owner** | Les fondateurs (direction métier) | Exprime les besoins, priorise le backlog, valide les livraisons en recette |
| **Architecte logiciel** | L'architecte recruté (ex lead developer) | Choix d'architecture et de technologies, normes de code, revue des sujets structurants, garant des attributs de qualité |
| **Développeur** | Les 2 développeurs juniors | Conçoit et code les fonctionnalités, écrit les tests unitaires et d'intégration, corrige les anomalies |
| **DevOps / SRE** | **Recruté pour la V1** (ADR-0003), épaulé par le technicien | Cluster Kubernetes managé (nœuds, manifestes, secrets, réseau), pipeline CI/CD, supervision et alertes, sauvegardes, astreinte, puis GitLab auto-hébergé le jour de la bascule |
| **Testeur / QA** | Rôle partagé (développeurs + MOA pour la recette) | Stratégie de tests, tests fonctionnels et de non-régression, recette avec la MOA |
| **Référent sécurité** | L'architecte au départ, prestataire ou recrutement ensuite | Analyse de risques, règles de sécurité du pipeline, suivi des vulnérabilités, gestion des incidents |
| **Exploitation / support** | Le technicien en place | Exploitation au quotidien, sauvegardes, premier niveau de support des magasins |
| **Modérateur communauté** | Métier côté entreprise (équipe fanzine ou magasins) | Modère le troc et le chat, remonte les abus et les besoins d'évolution |

## Qui fait quoi à chaque étape du cycle DevSecOps (matrice RACI)

R = réalise · A = décide et rend des comptes · C = consulté · I = informé

| Étape | MOA | Architecte | Développeur | DevOps | Testeur | Sécurité | Exploitation |
|---|---|---|---|---|---|---|---|
| Planifier | A | R | C | C | C | C | I |
| Coder | I | A | R | I | C | C | |
| Construire et intégrer | | A | R | R | I | C | |
| Tester | C | A | R | C | R | C | |
| Publier (release) | A | R | I | R | C | C | I |
| Déployer | I | A | I | R | I | C | C |
| Exploiter et maintenir | I | C | C | C | | C | R/A |
| Superviser | I | C | C | R | | R | A |

## Les interactions qui comptent

- **MOA ↔ architecte** : la MOA dit *quoi* et *pourquoi*, l'architecte dit *comment* et *à quel coût*. Point hebdomadaire de priorisation du backlog.
- **Architecte ↔ développeurs** : revue de code sur chaque demande de fusion, décisions d'architecture tracées dans le dépôt.
- **Développeurs ↔ DevOps** : le pipeline appartient à toute l'équipe ; un pipeline rouge bloque la fusion, quel que soit le métier.
- **Sécurité ↔ tous** : les règles de sécurité sont des étapes automatiques du pipeline (pas un contrôle à la fin) ; les vulnérabilités trouvées partent dans le backlog avec une priorité.
- **Exploitation ↔ développeurs** : les alertes de production et les retours des magasins reviennent dans le backlog (boucle d'amélioration continue).
- **Modérateurs ↔ MOA** : les signalements du troc et du chat alimentent les évolutions de la modération.
