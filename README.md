# Jackpot Immo

Site immobilier responsive en français, construit avec React, TypeScript, Vite et Supabase. Les identifiants techniques historiques du dépôt, du package et du projet Supabase BM-IMMOBILIER restent inchangés; seul le nom de marque affiché est passé à Jackpot Immo.

## Développement

1. `npm install`
2. Copier `.env.example` vers `.env.local` et renseigner `VITE_SUPABASE_URL` et `VITE_SUPABASE_ANON_KEY` avec l'URL du projet autorisé et sa clé publishable/anon. Ne jamais utiliser une clé service-role dans l'application web.
3. Projet Supabase utilisé : `krxpaddciyvjkbbcczaa`. Les migrations à appliquer se trouvent dans `supabase/migrations/`.
4. L'accès administrateur est réservé aux comptes dont l'identifiant figure dans `public.administrators`; l'application vérifie le compte et les politiques RLS protègent les opérations. Ne pas activer l'inscription publique.
5. `npm run dev`; validation : `npm run test:watermark` et `npm run build`.

## Données privées et photos

Le numéro du propriétaire est conservé dans `property_private_contacts`, séparé des biens lisibles publiquement. La table n'accorde aucun privilège à `anon`, et sa politique RLS autorise les opérations uniquement à `public.is_agency_admin()`.

Les photos originales sont conservées séparément dans le bucket privé `property-photos`; les galeries utilisent les dérivés filigranés WebP. Le logo actuellement présent dans `public/bm-immobilier-logo.png` et utilisé par le filigrane est encore l'ancien logo BM-IMMOBILIER. Le remplacer par le fichier officiel Jackpot Immo dès qu'il sera fourni; ne pas le remplacer par un logo recréé. Le système de traitement des photos existantes est disponible dans **Admin → Biens**.

## Marque et informations à fournir

L'interface, les métadonnées SEO et le nom d'agence public ont été mis à jour vers **Jackpot Immo**. Le logo officiel Jackpot Immo reste à fournir. Les coordonnées existantes (téléphone, adresse e-mail, adresse) sont conservées, notamment `agenceimmobilierebm@gmail.com`; elles ne seront changées qu'après réception des nouvelles coordonnées confirmées. Les mentions légales comportent toujours des champs à compléter avec les informations officielles de l'agence.

## Déploiement

Vercel : framework Vite, répertoire racine `.`, commande de build `npm run build`, sortie `dist`, réécritures SPA dans `vercel.json`. Variables frontend à configurer dans les environnements Vercel Production, Preview et Development : `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY` (clé publishable/anon uniquement). Ne jamais committer `.env` ou `.env.local`; `.env.example` ne contient que les noms des variables.
