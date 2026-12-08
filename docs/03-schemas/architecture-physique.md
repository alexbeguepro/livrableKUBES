# Architecture physique de petitemaisonepouvante.com (V1)

Critère de la grille (2 pts) : « l’architecture physique présente les principaux composants et leur interaction (regroupement des composants métiers logiques au sein de services physiques, interaction entre les composants et systèmes de BDD et/ou de messagerie, etc.) ». Les consignes demandent un schéma **sans technologies** et les **responsabilités de chaque composant** à l’oral.

![Architecture physique](architecture-physique.png)

Schéma fait maison : [`architecture-physique.drawio`](architecture-physique.drawio). Choix argumentés dans l’[ADR-0003](../adr/0003-kubernetes-des-la-v1-et-architecture.md).

## Le regroupement logique → physique

| Service physique | Composants logiques qu’il regroupe | Pourquoi ensemble |
|---|---|---|
| **Application web** (plusieurs instances identiques) | Front web, catalogue et recherche, commandes et paiement, abonnements et fanzine, news, troc, chat, notifications (affichage en direct), back-office | Ils répondent aux utilisateurs, évoluent au même rythme et partagent la même session : un seul déploiement, une seule montée en charge |
| **Worker** (instances ajoutables à chaud) | Envoi des notifications, calcul des recommandations, synchronisation des stocks des magasins, e-mails et factures | Traitements lents ou volumineux qui ne doivent jamais ralentir une page |
| **Bus de messages** | Transport des événements : objet proposé, commande validée, article consulté, stock modifié, abonnement à renouveler | Découple l’application du worker : chacun peut tomber, redémarrer ou monter en charge sans bloquer l’autre |
| **Fournisseur d’identité** | Comptes, connexion, double authentification, rôles | Composant de sécurité à part, réutilisable par les futurs services |
| **Données** | Base transactionnelle, base catalogue et contenus, index de recherche, stockage de fichiers, cache, sauvegardes | Chaque type de donnée sur le stockage adapté à son usage |

## Responsabilités, zone par zone

- **Protection d’entrée** : bloque les attaques connues et les dénis de service, sert les fichiers statiques depuis un cache.
- **Répartiteur + passerelle** : distribue les requêtes entre les instances, vérifie les jetons d’accès, limite le débit par client.
- **Fournisseur d’identité** : seul composant qui voit les mots de passe ; il délivre des jetons aux autres.
- **Application web** : sert les pages et l’API ; ses modules ne se parlent que par leurs interfaces ou par événements, jamais en lisant les données d’un autre module.
- **Bus de messages** : garantit qu’un événement publié est livré, une fois à un worker pour les traitements, à chaque instance de l’application pour les vues en direct.
- **Worker** : exécute les traitements en différé et republie leurs résultats (par exemple « notification créée »).
- **Données** : répliquées et sauvegardées hors du site principal ; seules les instances de la plateforme y ont accès.
- **Supervision transverse** : collecte journaux, métriques et alertes de toutes les zones ; tient l’inventaire à jour.
- **Systèmes externes et SI existant** : échanges automatisés et tracés, qui remplacent les fichiers CSV manuels.

## Un exemple qui traverse le schéma

Lucie propose une figurine au troc → l’application enregistre l’annonce et publie « objet proposé » sur le bus → un worker cherche les membres qui suivent les figurines et publie « notification créée » → chaque instance de l’application la reçoit et l’affiche en direct à Morgane. C’est ce parcours que montre la démo, et que le pipeline teste à chaque push.

## Évolutions

Un module devient un service physique séparé quand il doit monter en charge ou être livré seul : enchères en direct (V2), diffusion des productions d’Evil Ed (V2), projections du festival en ligne (V3). Le bus de messages permet ce découpage sans réécrire le reste.
