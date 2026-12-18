# RunFuel

Application de suivi pour la préparation du semi-marathon. Le point d'entrée actuel est `index.html`; les données sont encore conservées dans le stockage local du navigateur.

## Données et confidentialité

- Le fichier Excel source n'est pas inclus dans le dépôt.
- Le HTML contient des données personnelles de suivi : conserver ce dépôt en privé.
- Aucune donnée n'est envoyée vers Supabase pour l'instant. La migration SQL prépare le schéma, mais la connexion, l'authentification et l'import restent à faire.
- Ne jamais ajouter de clé Supabase secrète ou de fichier `.env` au dépôt.

## Base de données

Le schéma cible PostgreSQL via Supabase : profils, semaines et sorties, nutrition, modèles de séances, séances réellement effectuées, séries et jalons. Les politiques RLS limitent les lignes à l'utilisateur authentifié.

Migration initiale : `supabase/migrations/202612180001_runfuel_schema.sql`.

Avant de connecter une base distante, créer le projet Supabase, sauvegarder les données locales et tester la migration sur un projet de développement. Les données existantes du navigateur ne sont pas importées automatiquement.

## Lancer localement

Ouvrir `index.html` dans un navigateur moderne. Les bibliothèques visuelles actuelles sont chargées depuis des CDN.

## Interface mobile

Sous 768 px, la navigation passe en barre fixe en bas, les indicateurs du tableau de bord se rangent sur deux colonnes et les tableaux Course/Nutrition deviennent des cartes lisibles sans défilement horizontal. La palette sombre et les couleurs d'accent restent identiques. Entre 768 et 1023 px, la navigation latérale reste accessible via le bouton de menu.
