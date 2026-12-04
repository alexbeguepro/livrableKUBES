# Attributs de qualité logicielle — petitemaisonepouvante.com

Version 1 (phase 1, décembre 2026), à valider par le groupe. Vocabulaire repris de la norme ISO/IEC 25010.
Les cibles chiffrées sont des propositions de l'équipe : le sujet n'en donne aucune.

## En une phrase

La plateforme vend en ligne, stocke des comptes et des données personnelles, ouvre des espaces d'échange entre particuliers et doit tenir les pics du festival : **sécurité, disponibilité et performance** passent en premier ; **accessibilité, maintenabilité et interopérabilité** suivent, parce qu'elles sont imposées par le sujet ou par le SI existant.

## Les six attributs retenus

| # | Attribut | Ce qui l'impose dans le sujet | Cible proposée | Comment on le vérifie (type de test) |
|---|---|---|---|---|
| 1 | **Sécurité** (confidentialité, intégrité, authenticité) | Plateforme commerciale : « la sécurité est une contrainte forte ». Paiements, comptes clients, historique d'achats, chat et troc entre particuliers, données personnelles (RGPD). | Aucune vulnérabilité critique ou haute en production ; comptes d'administration et de modération avec double authentification ; données chiffrées en transit et au repos | Analyse statique du code, analyse des dépendances, scan des images, tests de sécurité dynamiques, test d'intrusion avant mise en ligne |
| 2 | **Fiabilité / disponibilité** | Vente en ligne 24 h/24, abonnements et renouvellements automatiques, liseuse du fanzine accessible à tout moment | 99,5 % de disponibilité mensuelle ; perte de données maximale 1 h (RPO) ; reprise en moins de 4 h (RTO) | Tests de bout en bout, tests de reprise (restauration de sauvegarde), tests de bascule |
| 3 | **Performance et montée en charge** | Pics de trafic du Petit Festival de l'Épouvante, sorties de figurines exclusives Evil Ed, V3 avec diffusion de films en places limitées | Pages catalogue servies en moins de 500 ms pour 95 % des requêtes ; tenir 5 fois le trafic moyen pendant le festival | Tests de charge, tests de stress, tests de performance comparés à une référence |
| 4 | **Utilisabilité et accessibilité** | Interface « fluide, ergonomique, conforme RGAA » ; public large de passionnés, sur ordinateur et mobile | Conformité RGAA (critères des niveaux A et AA) ; parcours d'achat en 3 étapes maximum depuis le panier | Tests d'accessibilité automatisés puis audit manuel, tests utilisateurs |
| 5 | **Maintenabilité et évolutivité** | Petite équipe (1 architecte, 2 développeurs juniors) ; évolutions annoncées : enchères (V2), diffusion Evil Ed et films du festival (V3) | 70 % de couverture de tests sur le code métier ; un nouveau service ajouté sans modifier les autres ; mise en production possible chaque semaine | Tests unitaires, tests de contrat entre services, revue de code systématique |
| 6 | **Interopérabilité** | SI « hétérogène, fragmenté » : stocks propres à chaque magasin, gestion fournisseurs et CRM hébergés chez un cloud français, échanges manuels en CSV, transporteur La Poste | Stock du site synchronisé avec les magasins sans saisie manuelle ; plus aucun échange CSV manuel pour les flux du site | Tests d'intégration avec les applications existantes, tests de contrat d'API |

Contrainte transverse, qui n'est pas un attribut à part : **hébergement en Europe**. Elle est traitée dans la sécurité (protection des données, RGPD) et dans le choix de l'hébergeur.

## Ce qu'on assume de ne pas prioriser

- **Portabilité multi-cloud** : un seul hébergeur européen suffit pour la V1.
- **Disponibilité « haute » (99,9 % et plus)** : le coût d'exploitation ne se justifie pas pour la taille de l'entreprise à ce stade. À revoir avec la V3 (diffusion vidéo à horaires fixes).

## Lien avec la suite

Chaque attribut se retrouve plus loin :
- dans le cycle DevSecOps (où il est contrôlé) ;
- dans les types de tests placés dans le pipeline (phase 2) ;
- dans la politique de sécurité (phase 3) pour l'attribut 1.
