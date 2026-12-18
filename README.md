# Hybrid

Application Hybrid de suivi pour la préparation du semi-marathon. Le point d'entrée est `index.html`; le stockage local reste actif et peut être synchronisé avec Supabase après configuration.

## Données et confidentialité

- Le fichier Excel source n'est pas inclus dans le dépôt.
- Le HTML contient des données personnelles de suivi : conserver ce dépôt en privé.
- La synchronisation Supabase utilise une connexion par lien magique envoyé par e-mail. Sans configuration valide, l'application reste en stockage local.
- `supabase-config.js` contient uniquement l'URL du projet et sa clé publique (`anon`/publishable), qui peuvent être exposées dans une application web. Ne jamais y mettre la clé `service_role` ou une clé secrète.
- Les données Excel déjà présentes dans le navigateur sont importées au premier accès à un compte Supabase. Si le compte contient déjà une sauvegarde, celle-ci remplace l'état local affiché; une copie locale est conservée dans `localStorage` sous `hybrid_local_backup_<user-id>`.

## Base de données

Le schéma PostgreSQL via Supabase comprend les tables métier ainsi qu'une sauvegarde JSON privée de l'état complet de l'application. Les politiques RLS limitent chaque utilisateur à ses propres données.

Migrations : `supabase/migrations/202612180001_runfuel_schema.sql` et `supabase/migrations/202612180002_hybrid_app_state.sql`.

Pour activer la synchronisation :

1. Créer un projet Supabase, puis exécuter les deux migrations dans l'ordre depuis le SQL Editor (ou déployer le dossier `supabase/migrations` avec la CLI Supabase).
2. Dans Authentication → URL Configuration, autoriser l'URL de l'application GitHub Pages comme site et redirect URL.
3. Renseigner l'URL du projet et sa clé publique dans `supabase-config.js`.
4. Publier le dépôt, ouvrir Réglages → Sauvegarde Supabase et demander le lien de connexion par e-mail.

Ne pas partager les données de suivi personnelles avec un projet public non maîtrisé.

## Lancer localement

Ouvrir `index.html` dans un navigateur moderne. Les bibliothèques visuelles actuelles sont chargées depuis des CDN.

## Interface mobile

Sous 768 px, Accueil est placé au centre de la barre fixe du bas, les textes secondaires sont réduits et les tableaux Course/Nutrition deviennent des cartes lisibles sans défilement horizontal. Entre 768 et 1023 px, la navigation latérale reste accessible via le bouton de menu.

## Publication

GitHub Pages est déjà activé pour ce dépôt. Après publication sur `main`, l'application est accessible à `https://arthursongwa.github.io/Hybrid/`.
