# Politique de sécurité de La Petite Maison de l’Épouvante

Version du 8 décembre 2026 (phase 3). Critère de la grille (2 pts) : « les axes principaux de la politique de sécurité proposée garantissent la protection du SI dans lequel l’application à développer est intégrée. La politique de sécurité prend en compte le principe d’amélioration continue. »

Les consignes imposent quatre éléments, traités dans l’ordre : **inventaire du parc applicatif** (§2), **scans de sécurité** (§3), **supervision des applications et infrastructures** (§4), **analyse des risques et gestion des incidents** (§5 et §6). L’amélioration continue fait l’objet du §7.

## 1. Les sept axes, en résumé

| # | Axe | Ce qu’il protège | Engagement principal |
|---|---|---|---|
| 1 | **Connaître** : inventaire du parc applicatif | Tout le SI, actuel et futur | Aucun actif sans propriétaire ni criticité ; revue trimestrielle |
| 2 | **Contrôler l’accès** : identités et droits | Comptes clients, back-office, outils | Double authentification pour tout accès interne ; moindre privilège ; revue des accès chaque trimestre |
| 3 | **Construire sûr** : DevSecOps | La nouvelle plateforme | Scans à chaque commit et à chaque push ; une vulnérabilité critique bloque la livraison |
| 4 | **Protéger les données** | Clients, paiements, contenus payants, productions Evil Ed | Hébergement en Europe, chiffrement, cartes bancaires jamais stockées chez nous, sauvegardes 3-2-1 |
| 5 | **Surveiller** : supervision | Applications et infrastructures | Alertes avec un destinataire nommé et un délai de réaction |
| 6 | **Réagir** : gestion des incidents | Continuité de l’activité | Procédure écrite, fiches réflexes, notification CNIL sous 72 h si fuite de données personnelles |
| 7 | **S’améliorer** | La politique elle-même | Chaque incident ou alerte produit une règle nouvelle, d’abord dans le pipeline |

## 2. Inventaire du parc applicatif

L’inventaire est un fichier versionné dans le dépôt de l’équipe (`inventaire.yaml`), complété automatiquement pour la plateforme : chaque image a son SBOM (liste de ses composants, produite par le pipeline), chaque ressource Kubernetes porte les étiquettes `proprietaire` et `criticite`.

| Actif | Où | Données sensibles | Criticité | Propriétaire | Risque principal | Mesures |
|---|---|---|---|---|---|---|
| **Nouvelle plateforme** (site, worker, bus d’événements) | Kubernetes managé, hébergeur européen | Comptes, commandes, troc, chat | Critique | Architecte | Fuite de données, indisponibilité | Tout ce document |
| Bases de données de la plateforme | Service managé, même hébergeur | Comptes, historiques d’achat | Critique | DevOps | Fuite, perte | Chiffrement, sauvegardes quotidiennes hors région, accès réseau limité aux pods |
| Fournisseur d’identité | Auto-hébergé sur la plateforme | Identifiants | Critique | DevOps | Prise de contrôle de comptes | Double authentification, limitation des tentatives |
| Prestataire de paiement | Externe, certifié PCI DSS | Cartes bancaires | Critique | Direction | Fraude | Page de paiement hébergée chez le prestataire : aucune carte ne transite par nos serveurs |
| Applications de gestion (stock, fournisseurs, CRM) | Fournisseur cloud français | Clients, fournisseurs | Élevée | Technicien | Accès illégitime, échanges CSV non maîtrisés | Double authentification, remplacement des CSV par des échanges automatisés et tracés |
| Site vitrine actuel (CMS) | Hébergement actuel | Abonnés newsletter | Moyenne, puis retiré | Technicien | Extension vulnérable, défiguration | Mises à jour hebdomadaires jusqu’à la bascule, puis arrêt et redirection |
| Site vitrine d’Evil Ed | À préciser | Contacts, crowdfunding | Moyenne | Evil Ed | Défiguration | Inclus dans les scans externes mensuels |
| Serveur de fichiers (magasin de Paris, accès VPN) | Local | Documents internes, fanzine | Élevée | Technicien | **Rançongiciel** via un accès VPN volé | Double authentification sur le VPN, sauvegardes Veeam avec copie hors ligne et immuable, restauration testée |
| Infrastructure média d’Evil Ed (serveur redondé sur 2 nœuds) | Bureau parisien | Rushes, film italien inédit | Élevée | Evil Ed | Fuite d’une œuvre inédite, rançongiciel | Réseau séparé, accès nominatifs, copie hors site chiffrée (la redondance n’est pas une sauvegarde) |
| Caisses des 4 magasins (dont Londres) | Magasins | Ventes, parfois cartes | Élevée | Responsables de magasin | Intrusion depuis le réseau du magasin | Réseau des caisses séparé du Wi-Fi et des postes |
| Messagerie Gmail | Google | Échanges internes et clients | Élevée | Direction | Hameçonnage | Double authentification, sensibilisation, règles de transfert surveillées |
| Postes Ubuntu, station Mac | Magasins, bureau | Divers | Moyenne | Technicien | Logiciel malveillant, vol | Mises à jour automatiques, disques chiffrés |
| Outils de développement (GitHub, GitLab, registre d’images, runner) | Cloud, Mac d’Alex pour la démo | Code, secrets du pipeline | Élevée | Architecte | Vol de jeton, paquet malveillant | Actions figées sur leur empreinte, secrets dans le coffre du pipeline, Gitleaks au commit, jetons à durée limitée |

**Magasin de Londres** : le Royaume-Uni est hors de l’Union européenne. Les données clients peuvent y circuler librement grâce à la décision d’adéquation de la Commission européenne, renouvelée le 19 décembre 2025 jusqu’au 27 décembre 2031. Le transfert reste noté au registre des traitements et réexaminé si cette décision change.

## 3. Scans de sécurité

| Moment | Ce qui est scanné | Effet | État |
|---|---|---|---|
| Au commit, sur le poste | Secrets (Gitleaks), qualité du code (Biome) | Commit refusé | **En place** (Lefthook) |
| Au push, sur le poste | Tests unitaires et d’intégration | Push refusé | **En place** |
| Dans le pipeline, à chaque push | Secrets, analyse statique du code (Semgrep, SAST de GitLab), dépendances (npm audit), image Docker (Trivy) | Une vulnérabilité critique ou élevée **bloque** la publication de l’image | **En place**, sur GitHub et GitLab |
| Après le déploiement de recette | Scan dynamique de l’application en marche (DAST), accessibilité | Bloquant avant la production | À ajouter |
| En continu, en production | Ré-analyse quotidienne des images déjà publiées (une faille peut être découverte après coup), configuration du cluster | Ticket de correction | À mettre en place par le DevOps |
| Une fois par mois | Scan externe des sites exposés (plateforme, CMS, site d’Evil Ed, VPN) | Ticket de correction | À mettre en place |
| Une fois par an | Test d’intrusion par un prestataire | Plan d’action | Avant l’ouverture, puis chaque année |

**Délais de correction** : critique 48 h, élevée 7 jours, moyenne 30 jours, faible au fil de l’eau. Une exception doit être écrite, datée et signée par l’architecte.

Preuves déjà visibles dans nos démos : Semgrep a bloqué un conteneur RabbitMQ sans durcissement (run #12), Trivy a imposé de retirer npm de l’image, Gitleaks bloque tout jeton avant le commit.

## 4. Supervision des applications et des infrastructures

| Ce qu’on surveille | Indicateur | Seuil d’alerte | Qui est prévenu |
|---|---|---|---|
| Disponibilité vue de l’extérieur | Réponse de `/health` toutes les minutes, depuis un autre pays européen | 2 échecs consécutifs | DevOps d’astreinte (téléphone) |
| Expérience client | Temps de réponse au 95e centile, taux d’erreurs 5xx | > 800 ms ou > 1 % pendant 5 min | DevOps |
| Bus d’événements | Messages en attente dans les files, messages rejetés | > 1 000 en attente ou tout rejet répété | DevOps, développeur du module |
| Plateforme Kubernetes | Pods qui redémarrent en boucle, nœuds indisponibles, CPU et mémoire | Redémarrages > 3 en 10 min ; nœud indisponible | DevOps |
| Sécurité de l’application | Échecs de connexion, comptes bloqués, actions d’administration, changements de moyen de paiement | Pic anormal (x10 en 5 min) | DevOps et référent sécurité |
| Sécurité de la plateforme | Journal d’audit de l’API Kubernetes, nouvelles vulnérabilités dans les images en production | Accès hors pipeline ou hors DevOps ; vulnérabilité critique | Référent sécurité |
| SI existant | Sauvegardes Veeam, connexions VPN, espace disque du serveur de fichiers | Sauvegarde en échec ; connexion VPN la nuit ou depuis l’étranger | Technicien |

Les journaux sont centralisés hors des machines qui les produisent (un attaquant ne doit pas pouvoir les effacer), conservés 12 mois, sans mot de passe ni donnée de carte. Chaque alerte a un destinataire et une fiche réflexe ; une alerte que personne ne traite est supprimée ou corrigée en revue mensuelle.

## 5. Analyse des risques : EBIOS Risk Manager allégée

Méthode de l’ANSSI, en cinq ateliers, adaptée à notre taille.

### Atelier 1 : socle de sécurité et événements redoutés

| Valeur métier | Événement redouté | Gravité (1 à 4) |
|---|---|---|
| Vente en ligne | Plateforme indisponible pendant le festival ou les fêtes | 3 |
| Données clients | Fuite des comptes, adresses, historiques d’achat | 4 |
| Paiements | Fraude, détournement de paiements | 4 |
| Communauté (troc, chat) | Arnaques, contenus illicites, harcèlement | 3 |
| Contenus payants (fanzine numérique) | Diffusion pirate | 2 |
| Productions d’Evil Ed | Fuite d’un épisode ou du film inédit avant sa sortie | 3 |
| Documents internes | Chiffrement par rançongiciel | 3 |

Socle : RGPD, recommandations de l’ANSSI (hygiène informatique), PCI DSS par l’intermédiaire du prestataire de paiement, RGAA pour l’accessibilité.

### Atelier 2 : sources de risque

Cybercriminels (rançon, revente de données et de cartes), fraudeurs (faux comptes, arnaques au troc), pirates de contenus (fanzine, films inédits), trolls et harceleurs (espace communautaire), erreur ou malveillance interne (accès trop larges, technicien seul à tout gérer).

### Atelier 3 : scénarios stratégiques (par où passerait l’attaquant)

L’écosystème est le point faible : un fournisseur ou un accès tiers (hébergeur, prestataire de paiement, extension du CMS, paquet npm, compte du technicien, VPN) est souvent plus facile à attaquer que la plateforme elle-même.

### Atelier 4 : scénarios opérationnels

Vraisemblance et gravité de 1 à 4 ; risque = V × G.

| # | Scénario | V | G | Risque initial | Mesures | Risque résiduel |
|---|---|---|---|---|---|---|
| S1 | **Rançongiciel** : identifiants VPN volés par hameçonnage, chiffrement du serveur de fichiers de Paris et de ses sauvegardes accessibles | 3 | 3 | **9** | Double authentification sur le VPN, copie Veeam hors ligne et immuable, restauration testée chaque trimestre, alerte sur connexion VPN inhabituelle | 3 |
| S2 | **Fuite de la base clients** : injection ou dépendance vulnérable dans la plateforme | 2 | 4 | **8** | SAST, analyse des dépendances et DAST dans le pipeline, requêtes paramétrées, base inaccessible hors des pods, chiffrement | 4 |
| S3 | **Prise de contrôle de comptes** par essais massifs de mots de passe volés ailleurs, puis achats ou arnaques au troc | 3 | 3 | **9** | Limitation des tentatives, double authentification proposée, alerte sur pic d’échecs, modération du troc, notification au client à chaque connexion nouvelle | 4 |
| S4 | **Chaîne logicielle compromise** : paquet npm malveillant ou jeton du pipeline volé | 2 | 4 | **8** | Dépendances verrouillées (`package-lock.json`), actions figées sur leur empreinte, Gitleaks, jetons à droits minimaux et courte durée, image signée | 4 |
| S5 | **Fuite d’une production Evil Ed** (rushes, film inédit) depuis l’infrastructure média | 2 | 3 | **6** | Réseau séparé, accès nominatifs, journalisation des copies, diffusion en ligne future (V3) avec filigrane et accès limité dans le temps | 3 |

### Atelier 5 : traitement

Les mesures ci-dessus forment le plan de traitement, priorisé par risque initial : S1 et S3 d’abord (avant l’ouverture), puis S2 et S4 (déjà largement couverts par le pipeline), puis S5. Le risque résiduel est accepté par la direction et revu à chaque cycle (§7).

## 6. Gestion des incidents de sécurité

Processus inspiré de l’ISO 27035 et du guide NIST SP 800-61 :

1. **Préparer** : contacts à jour (hébergeur, prestataire de paiement, assureur, CNIL), fiches réflexes (rançongiciel, fuite de données, compte compromis, défiguration), sauvegardes vérifiées, exercice une fois par an.
2. **Détecter** : alerte de supervision, signalement d’un client ou d’un salarié (adresse unique `securite@`), alerte d’un fournisseur.
3. **Qualifier** : en moins d’une heure, le référent sécurité décide s’il s’agit d’un incident, de sa gravité et de qui prévenir.
4. **Contenir** : isoler (couper un accès VPN, retirer un pod, révoquer un jeton, passer le site en maintenance), **sans effacer les traces**.
5. **Éradiquer et restaurer** : corriger, redéployer une image saine par le pipeline, restaurer depuis une sauvegarde vérifiée.
6. **Notifier** : en cas de violation de données personnelles, la CNIL sous 72 h (article 33 du RGPD) et les personnes concernées si le risque est élevé ; plainte et signalement sur cybermalveillance.gouv.fr si besoin.
7. **Tirer les leçons** : retour d’expérience sous 2 semaines, sans recherche de coupable, avec actions datées (voir §7).

Rôles : le référent sécurité pilote, le DevOps agit sur l’infrastructure, l’architecte et les développeurs corrigent le code, la direction décide de la communication et des notifications.

## 7. Amélioration continue

La politique suit une boucle **Planifier → Faire → Vérifier → Agir** calée sur le cycle DevSecOps.

| Rythme | Ce qu’on revoit |
|---|---|
| À chaque sprint | Vulnérabilités ouvertes et délais de correction, alertes de la période |
| Chaque trimestre | Inventaire, droits d’accès, test de restauration, cycle opérationnel d’EBIOS (ateliers 4 et 5) |
| Chaque année | Cycle stratégique d’EBIOS (ateliers 1 à 3), test d’intrusion, exercice de crise, mise à jour de cette politique |
| Après chaque incident ou nouvelle version majeure (V2 enchères, V3 diffusion) | Analyse de risques ciblée et retour d’expérience |

**Indicateurs suivis** : délai moyen de correction des vulnérabilités critiques, part des images scannées et sans vulnérabilité critique en production, délai de détection et de rétablissement des incidents, secrets bloqués au commit, taux de restauration réussie.

**Règle d’or** : chaque incident ou presque-incident devient un contrôle automatique, d’abord dans le pipeline. Exemples vécus pendant le projet :

- un jeton Coolify collé en clair dans une conversation → jeton révoqué et **hook Gitleaks** au commit sur tous les postes ;
- un conteneur RabbitMQ sans durcissement signalé par Semgrep → `securityContext` imposé à tous les manifestes ;
- npm présent dans l’image avec une faille critique signalée par Trivy → image allégée et scan bloquant.

## 8. Place dans le cycle DevSecOps

| Phase du cycle | Mesure de sécurité |
|---|---|
| Planifier | Analyse de risques EBIOS, exigences de sécurité dans chaque fonctionnalité |
| Coder | Règles de code sûr, revue de code, hooks Gitleaks et Biome |
| Construire | SAST, dépendances, secrets, scan et SBOM de l’image |
| Tester | Tests de sécurité dynamiques, accessibilité, charge |
| Publier | Image signée, scan bloquant |
| Déployer | Configuration décrite en code, secrets dans le coffre, moindre privilège |
| Exploiter | Correctifs, sauvegardes, revue des accès |
| Superviser | Alertes, journaux centralisés, gestion des incidents, retour d’expérience vers « Planifier » |
