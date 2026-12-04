# Synthèse du sujet — PC3 « Superviser et assurer le développement des applications logicielles »

Notre résumé des trois documents CESI du projet (contexte « La Petite Maison de l’Épouvante », consignes, grille d’évaluation). Les originaux font foi : ils sont sur l’espace du cours, pas dans ce dépôt public.

## 1. Contexte de l’entreprise (fictive)

- Fondée il y a un peu moins de 10 ans par 5 passionnés d’horreur, dont 2 anciens d’ESN (un admin systèmes et réseaux, un architecte de solution).
- Activité d’origine : fanzine horreur, élargi au fantastique et à l’heroic fantasy ; papier et numérique, 4 numéros par an sur abonnement.
- Magasins à Angoulême, Aix-en-Provence et Lyon, plus Londres depuis l’an dernier. Chaque magasin a son stock et sa caisse ; transferts entre magasins en cas de rupture ; contrat transporteur La Poste.
- Site actuel : vitrine sous CMS, sans vente en ligne.
- Petit Festival de l’Épouvante chaque année : projections, produits dérivés, masterclasses, tournois de jeux de plateau.
- Collectif Evil Ed (production et édition) : web série « L’Orc », BD, autres séries en préparation, restauration d’un film italien.
- SI « très hétérogène, fragmenté » : un technicien, aidé ponctuellement par les 2 fondateurs ex-IT. Gestion de stock, fournisseurs et CRM chez un cloud français ; échanges manuels en CSV ; postes Ubuntu, une station Mac ; serveur de fichiers en VPN, sauvegardes.
- Nouvelle équipe IT : 1 architecte (ex lead developer) + 2 développeurs juniors. Le groupe joue cette équipe ; pour l’écrit individuel, chacun joue l’architecte. De nouvelles embauches sont possibles.

À noter : le texte cite un « magasin de Paris » absent de la liste des magasins. Hypothèse retenue : un local technique (serveur de fichiers, station Mac).

## 2. Exigences de petitemaisonepouvante.com

- **Vente en ligne** : produits des magasins + figurines Evil Ed exclusives au site ; numéros du fanzine lisibles dans une liseuse ; abonnement papier et numérique.
- **Recommandation** de produits selon les recherches et les achats.
- **Troc et dons entre particuliers**, avec notification automatique selon les centres d’intérêt et modération.
- **Espace utilisateur** : articles proposés et recherchés, réglages, chat entre passionnés, suivi et historique des achats.
- News accessibles à tous ; interface conforme **RGAA** ; hébergement **en Europe** souhaité ; **sécurité = contrainte forte**.
- Évolutions : V2 enchères + diffusion des productions Evil Ed ; peut-être V3 diffusion des films du festival en places limitées.

## 3. Travail demandé

Présenter à la direction notre démarche de développement : **20 min + 15 min de questions**, avec **deux démonstrations obligatoires** (2 solutions CI/CD, 2 solutions techniques) ; au moins 10 min de démo conseillées.

1. **Processus de développement** : attributs qualité justifiés ; cycle DevSecOps schématisé ; métiers et interactions.
2. **Technologies** : architecture physique **sans nommer de technologie** ; 2 CI/CD comparées en démo ; 2 solutions techniques comparées en démo ; schéma des composants de l’orchestrateur (control plane, etcd, kubelet…) ; types de tests placés dans le pipeline, sans citer d’outils.
3. **Politique de sécurité** intégrée au DevSecOps : inventaire du parc applicatif, scans, supervision, analyse de risques, amélioration continue.
4. **Organisation** en ouverture, **retour d’expérience** du groupe en conclusion.

Schémas faits par nous, jamais repris du web. Le sujet est ouvert : on peut ajouter des éléments qui ne contredisent pas le contexte.

## 4. Barème (résumé)

**Collectif /20** : architecture physique 2 · 2 CI/CD en démo 3 · 2 solutions techniques en démo 3 · cycle DevSecOps 2 · métiers 1 · architecture de l’orchestrateur 2 · attributs qualité 1 · tests dans le pipeline 2 · politique de sécurité 2 · organisation et bilan 1 · qualité de la présentation 1.

**Individuel /12** : participation 2 · **maîtrise des outils 3** · **réaction face à un imprévu 4** · animation 2 · réponses argumentées 1.

**Note finale** : l’individuel compte **deux fois** plus que le collectif. Chacun doit donc tenir sa part de démo et savoir répondre seul.
