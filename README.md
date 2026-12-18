# Hybrid

Application Hybrid de suivi pour la préparation du semi-marathon. Le point d'entrée est `index.html`; les données sont enregistrées localement et synchronisées avec Supabase après connexion par code.

## Données et confidentialité

- Le fichier Excel source n'est pas inclus dans le dépôt.
- Le HTML contient des données personnelles de suivi : conserver ce dépôt en privé.
- La connexion se fait avec un code personnel à 4 chiffres; aucun e-mail n'est envoyé.
- Un code à 4 chiffres est facile à deviner et ne dispose pas de récupération. Ne le réutilise pas comme mot de passe pour un autre service.
- `supabase-config.js` contient uniquement l'URL du projet et sa clé publique (`anon`/publishable), qui peuvent être exposées dans une application web. Ne jamais y mettre la clé `service_role` ou une clé secrète.
- Les données Excel déjà présentes dans le navigateur sont importées au premier accès à un compte Supabase. Si le compte contient déjà une sauvegarde, celle-ci remplace l'état local affiché; une copie locale est conservée dans `localStorage` sous `hybrid_local_backup_<user-id>`.

## Base de données

Hybrid sauvegarde l'état complet de l'application dans une seule ligne privée par utilisateur, dans la table `user_app_state`. Le fichier `supabase-setup.sql`, à côté de `index.html`, crée cette table et sa protection RLS. Il suffit de l'exécuter une fois dans SQL Editor de Supabase.

Pour activer la synchronisation :

1. Ouvrir SQL Editor dans le projet Supabase et exécuter le contenu de `supabase-setup.sql`.
2. Dans Authentication → Sign In / Providers, désactiver **Confirm email** pour autoriser les comptes sans boîte mail.
3. Publier les fichiers du dépôt sur GitHub Pages, puis ouvrir le site sur téléphone ou PC.
4. Créer un code personnel unique, puis utiliser ce même code sur tes appareils. Chaque personne doit choisir son propre code.

La migration historique `supabase/migrations/202612180001_runfuel_schema.sql` n'est pas nécessaire pour cette version simplifiée.

Ne pas partager les données de suivi personnelles avec un projet public non maîtrisé.

## Lancer localement

Ouvrir `index.html` dans un navigateur moderne. Les bibliothèques visuelles actuelles sont chargées depuis des CDN.

## Interface mobile

Sous 768 px, Accueil est placé au centre de la barre fixe du bas, les textes secondaires sont réduits et les tableaux Course/Nutrition deviennent des cartes lisibles sans défilement horizontal. Entre 768 et 1023 px, la navigation latérale reste accessible via le bouton de menu.

## Publication

GitHub Pages est déjà activé pour ce dépôt. Après publication sur `main`, l'application est accessible à `https://arthursongwa.github.io/Hybrid/`.
