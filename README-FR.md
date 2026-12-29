# ROB RUN DATABASE — kit de démarrage gratuit

Application web mobile installable (PWA), catalogue Supabase et import périodique des annonces Steam.

## Ce qui fonctionne dans le kit
- Interface mobile et navigation Accueil / Objets / Lieux / Probabilités / Patchs.
- Mode aperçu hors ligne et service worker.
- Connexion en lecture à Supabase.
- Schéma SQL pour objets, lieux, probabilités et patchs.
- GitHub Actions qui importe les annonces officielles Steam toutes les 6 heures.
- ROB RUN Steam App ID : `4262460`.

## Ce qui n'est PAS encore importé
Le catalogue complet communautaire, les positions de spawn détaillées et les probabilités individuelles ne sont pas inclus dans le zip. Il faut importer des données réellement récupérées et contrôler leur provenance. Le workflow Steam ne prétend pas extraire les objets du jeu : il synchronise uniquement les actualités Steam.

## Mise en ligne gratuite — étapes à effectuer avec tes comptes
1. Crée un dépôt GitHub et téléverse le contenu de ce dossier.
2. Crée un projet Supabase gratuit.
3. Dans Supabase > SQL Editor, exécute `supabase/schema.sql`.
4. Dans GitHub > Settings > Secrets and variables > Actions, ajoute :
   - `SUPABASE_URL` : URL du projet Supabase.
   - `SUPABASE_SERVICE_ROLE_KEY` : clé service_role (SECRET, ne jamais la mettre dans le site).
5. Dans GitHub > Actions, active les workflows et lance `Sync ROB RUN Steam news`.
6. Dans `config.js`, renseigne uniquement `SUPABASE_URL` et la clé publique `anon`/publishable de Supabase.
7. Publie le dossier sur GitHub Pages ou Vercel Hobby. Pour Vercel, importe le dépôt et utilise le dossier racine comme site statique.

## Installer sur iPhone
Une fois le site publié en HTTPS : ouvrir le lien dans Safari > bouton Partager > Sur l’écran d’accueil.

## Sécurité
- La clé `service_role` doit rester uniquement dans GitHub Secrets.
- La clé `anon` est publique ; les règles RLS du schéma limitent le navigateur à la lecture.
- N'active pas d'écriture publique anonyme.
- Les limites et conditions des offres gratuites peuvent changer.

## Sources de départ
- Steam : https://store.steampowered.com/app/4262460/ROB_RUN/
- Annonces : https://steamcommunity.com/app/4262460/announcements/
- API Steam news : https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4262460&count=100&maxlength=0&format=json
