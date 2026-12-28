# Sauvegarde et restauration de Sōzō

> **État au 29/12/2026 : prête, pas encore active.** Rien n'est copié tant que la partie 2 n'est pas faite.

## 1. Ce qui se passe chaque nuit, sans personne

Vers **3 h 17 (heure de Kinshasa)**, GitHub lance « Sauvegarde de nuit »
(`.github/workflows/sauvegarde-nuit.yml`), en deux tâches :

| Tâche | Ce qu'elle fait |
|---|---|
| `copie` | Lit toute la base en une seule fois, écrit un fichier **chiffré**, le relit, puis le range dans le coffre |
| `essai` | Sur une autre machine : reprend ce fichier **dans le coffre**, le restaure dans une base vierge et compare chaque table |

- **Le coffre** : un compartiment privé Cloudflare R2, hors de Supabase et de Render. `quotidien/2026-12-29.sauv` est
  la copie d'une nuit, `mensuel/2026-12.sauv` la première copie réussie du mois.
- **Conservation** : les 31 dernières nuits, et une copie par mois pendant un an.
- **Un échec** : la tâche devient rouge et GitHub écrit au propriétaire (partie 4).
- **Coût attendu** : 0 $. R2 offre 10 Go, et GitHub ne facture pas les tâches d'un dépôt public.

**Ce que la copie contient** : tous les comptes, livres, pages et leurs versions, couvertures, achats, reçus,
commentaires, réglages et le journal d'audit.

**Ce qu'elle ne contient pas** :
- les sessions (après une restauration, chacun se reconnecte) et les codes à 6 chiffres ;
- les secrets saisis dans Render et Cloudflare : ils restent chez eux ;
- les fichiers PDF, EPUB ou DOCX importés par les auteurs. Ils sont sur le disque de Render, que GitHub ne voit pas et
  que Render efface à chaque redéploiement. Le **texte** des livres, lui, est dans la base, donc dans la copie.

## 2. Mise en place (une fois, par le propriétaire)

Chaque valeur se copie d'un site et se colle directement dans GitHub. **N'en envoyez aucune dans une conversation.**

1. **Le coffre.** Cloudflare → **R2 object storage** → *Create bucket* → nom : `sozo-sauvegardes`. Laisser la
   localisation automatique, et le compartiment **privé** (aucun accès public).
2. **Le jeton du coffre.** Page R2, *Account Details* → **Manage** à côté de *API Tokens* → *Create Account API token* :
   - permission **Object Read & Write** ;
   - limité au seul compartiment `sozo-sauvegardes`.

   Garder la page ouverte : l'**Access Key ID** et la **Secret Access Key** ne s'affichent qu'une fois. L'**Account ID**
   est sur la page R2.
3. **La clé de chiffrement.** Ouvrir PowerShell et coller cette ligne. Rien ne s'affiche : la clé est dans le
   presse-papiers.

   ```powershell
   $o = New-Object byte[] 32; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($o); [Convert]::ToBase64String($o).Replace('+','-').Replace('/','_') | Set-Clipboard
   ```

   La coller **d'abord dans Bitwarden** (élément « Sōzō, clé des sauvegardes »), et l'écrire aussi sur papier, sous
   enveloppe. ⚠️ **Sans cette clé, aucune copie ne peut être relue, par personne.**
4. **Les secrets GitHub.** Dépôt `sozo` → *Settings* → *Secrets and variables* → *Actions* → onglet *Secrets* →
   *New repository secret*, un par un :

   | Nom | Valeur |
   |---|---|
   | `SOZO_CLE_SAUVEGARDE` | la clé de l'étape 3, copiée depuis Bitwarden |
   | `R2_ACCOUNT_ID` | étape 2 |
   | `R2_ACCESS_KEY_ID` | étape 2 |
   | `R2_SECRET_ACCESS_KEY` | étape 2 |
   | `R2_BUCKET` | `sozo-sauvegardes` |

   `SUPABASE_DB_URL` y est déjà, pour la tâche « Base Supabase active ».
5. **Le premier essai.** *Actions* → **Sauvegarde de nuit** → *Run workflow*. Quand les deux tâches sont vertes,
   `essai` se termine par « Restauration conforme : la base rendue est identique à la copie. »
6. **Allumer la nuit.** Même page qu'à l'étape 4, onglet *Variables* → *New repository variable* :
   `SAUVEGARDE_ACTIVE` = `oui`. Pour arrêter les copies de nuit, mettre `non`.

⚠️ **GitHub suspend les tâches planifiées d'un dépôt public après 60 jours sans commit** : les copies s'arrêtent alors.
Pendant une longue pause du projet, regarder une fois par mois si *Actions* → *Sauvegarde de nuit* tourne encore ;
sinon, *Enable workflow*.

## 3. Restaurer pour de vrai

Pour un vrai sinistre : base effacée, projet Supabase perdu. À répéter une fois **avant** d'en avoir besoin, dans un
projet d'essai. La restauration n'écrit que dans une base **vide** : elle refuse toute base qui contient déjà des données.

1. **Un projet Supabase neuf** (l'offre gratuite n'accepte que deux projets actifs : il faut parfois en mettre un en
   pause d'abord) :
   - même région, Francfort ; mot de passe de la base en lettres et chiffres seulement (un caractère spécial casserait
     l'adresse) ;
   - page *Data API* : **Enable Data API** éteint, comme sur le projet d'origine ;
   - *SQL Editor* : coller le contenu de `tools/sauvegarde/base-vierge.sql`, puis *Run*.
2. **La copie** : Cloudflare → R2 → `sozo-sauvegardes` → `quotidien` → la date voulue → **...** → *Download*.
3. **L'outil**, sur un ordinateur avec Python 3.11 et le dépôt. Dans PowerShell, depuis le dossier `sozo` :

   ```powershell
   py -3.11 -m venv backend_venv
   ```

   ```powershell
   $env:PYTHONUTF8 = '1'; backend_venv\Scripts\python -m pip install -r requirements.txt
   ```

   (Sans `PYTHONUTF8`, l'installation s'arrête sur les accents de `requirements.txt` : vu sur un Windows en français.)

4. **Les réglages**, dans la même fenêtre. Pour les deux dernières lignes : copier d'abord la valeur, puis lancer la
   ligne. Elle est lue dans le presse-papiers et ne s'affiche pas.

   ```powershell
   $env:SOZO_DB_BACKEND = 'postgres'; $env:SOZO_PG_ROLE = 'sozo_app'; $env:PGSSLMODE = 'require'; $env:PGCONNECT_TIMEOUT = '20'
   ```

   Adresse du projet **neuf** : Supabase → *Connect* → *Session pooler*. La préparer dans Bitwarden, avec le mot de
   passe de la base à la place du texte entre crochets (crochets compris), puis la copier :

   ```powershell
   $env:SOZO_DATABASE_URL = (Get-Clipboard -Raw).Trim()
   ```

   Clé de chiffrement (Bitwarden) :

   ```powershell
   $env:SOZO_CLE_SAUVEGARDE = (Get-Clipboard -Raw).Trim()
   ```

5. **La restauration** (adapter la date) :

   ```powershell
   backend_venv\Scripts\python backend\tools\sauvegarde.py restaurer "$HOME\Downloads\2026-12-29.sauv"
   ```

   Elle est réussie si la réponse commence par `{"ok": true`. Fermer ensuite cette fenêtre : les secrets partent avec elle.
6. **Rebrancher Sōzō** sur la base neuve : la nouvelle adresse dans `SOZO_DATABASE_URL` (Render, `sozo-api` →
   *Environment* → *Save and deploy*) et dans le secret GitHub `SUPABASE_DB_URL`. Puis se connecter avec son compte
   habituel, ouvrir un livre et l'atelier.

Ce qui a été écrit entre la dernière copie et la panne est perdu : au plus une journée.

| Date | Copie restaurée | Résultat | Connexion et livre vérifiés | Par |
|---|---|---|---|---|
| | | | | |

## 4. Si GitHub écrit que « Sauvegarde de nuit » a échoué

Ouvrir la tâche depuis l'e-mail, puis l'étape rouge. Les messages sont volontairement courts : ce journal est public.

| Message | Cause probable | Que faire |
|---|---|---|
| `Secret … absent`, `Secrets absents : …` | un secret manque ou a été renommé | partie 2, étape 4 |
| `ÉCHEC : psycopg.OperationalError` ou `ConnectionTimeout` | la base ne répond pas : projet Supabase en pause, ou adresse et mot de passe changés | ouvrir Supabase, relancer le projet, vérifier `SUPABASE_DB_URL` |
| `REFUS : Aucun compte dans cette base`, ou `ÉCHEC : psycopg.errors.…` avec un code | `SUPABASE_DB_URL` vise une autre base, ou une base neuve pas encore restaurée | corriger le secret ; les bonnes copies sont intactes |
| `REFUS : Clé de sauvegarde invalide` | clé mal recopiée | recopier `SOZO_CLE_SAUVEGARDE` depuis Bitwarden |
| `REFUS : Sauvegarde altérée, ou mauvaise clé`, `corrupted on transfer` | copie abîmée, ou clé changée entre les deux tâches | relancer ; si l'erreur revient, garder la copie de la veille |
| `Forbidden`, `Unauthorized` ou `AccessDenied` (`status code: 401` ou `403`) | jeton R2 expiré, supprimé, mal recopié, ou limité à un autre compartiment | partie 2, étapes 2 et 4 |
| `NoSuchBucket` | nom du compartiment | secret `R2_BUCKET` |
| `ÉCHEC : la base rendue diffère de la copie (…)` | la restauration ne redonne pas la même base | ne rien supprimer ; faire corriger l'outil avant tout |
| avertissement « Le ménage … a échoué » | le jeton n'a pas le droit d'effacer | la copie est bonne ; refaire le jeton (partie 2, étape 2) |

Pour relancer une nuit manquée : *Actions* → *Sauvegarde de nuit* → *Run workflow*.

**Changer la clé** : garder l'ancienne dans Bitwarden tant que des copies faites avec elle sont dans le coffre (un an).
Une copie ne se relit qu'avec la clé du jour où elle a été faite.
