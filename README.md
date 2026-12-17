# BM-IMMOBILIER

Site immobilier responsive en français, construit avec React, TypeScript, Vite et Supabase. L'interface n'inclut aucun bien fictif ni coordonnées d'agence inventées.

## Démarrage

1. `npm install`
2. Copier `.env.example` vers `.env.local` et renseigner l'URL Supabase et la clé publique (publishable/anon). La clé `service_role` ne doit jamais être utilisée côté client.
3. Appliquer `supabase/migrations/202612170001_initial_schema.sql` au projet BM-IMMOBILIER autorisé.
4. Créer un utilisateur via Supabase Auth. Faire ajouter son `user_id` par un propriétaire de projet autorisé dans `public.administrators` via le SQL Editor. Ne pas exposer de formulaire d'inscription publique.
5. `npm run dev`; production: `npm run build`.

Le site doit pointer sur le projet indiqué. La connexion Arena actuelle n'a présenté qu'un autre projet Supabase (réf. `ykikgmiuqbotdmggeajj`), donc aucune migration n'a été lancée dessus. Ne pas appliquer les migrations à ce projet par erreur. Référence demandée par le propriétaire : `zregwpbbgfjewsnskpbq`.

## Configuration opérationnelle à terminer

- Confirmer que le projet connecté `zregwpbbgfjewsnskpbq` est autorisé et reconnecter le compte Supabase correspondant.
- Remplacer `YOUR-DOMAIN` dans sitemap et robots après validation du domaine réel.
- Ajouter le logo fourni dans `public/` et l'utiliser au lieu du monogramme provisoire typographique (aucun fichier logo n'était présent dans le dépôt).
- Ajouter les fonctionnalités d'édition/création complètes des biens, de gestion photo dans l'admin et les paramètres de contact. La migration propose les tables, politiques et bucket privé.
- Configurer une protection anti-spam renforcée/rate limiting pour les demandes publiques avant lancement (le formulaire inclut une validation et un champ honeypot).
- Finaliser mentions légales, politique de confidentialité et détails de conservation des demandes avec les informations vérifiées de l'agence.

## Vercel

Importer `OussamaBellili1254/bm-immobilier` dans Vercel, framework Vite, commande de build `npm run build`, sortie `dist`, variables `VITE_SUPABASE_URL` et `VITE_SUPABASE_ANON_KEY`. Le projet Vercel existant n'était pas visible dans le compte connecté; aucun projet n'a été créé et aucun déploiement effectué.
