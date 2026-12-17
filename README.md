# GMAO – Clinique Les Mélodies (version hébergée sur GitHub Pages)

Application de gestion de maintenance (équipements, interventions, planning préventif, stock, demandes d'achat,
signalements du personnel, statistiques, impressions normalisées). Les données sont **centralisées dans votre projet
Supabase** : mêmes informations sur ordinateur et téléphone, mises à jour en continu.

## 1. Publier l'application sur GitHub Pages (5 minutes)

1. Sur GitHub : **New repository** → nom `gmao-clm` → **Public** (GitHub Pages est gratuit pour les dépôts publics).
   Ce dépôt ne contient **que le code de l'application, aucune donnée** : les données sont dans Supabase.
2. **Add file → Upload files** : déposez tout le contenu de ce dossier (`index.html`, `sw.js`, `manifest.webmanifest`,
   `icon-192.png`, `icon-512.png`, `.nojekyll`, dossier `supabase`) puis **Commit changes**.
3. **Settings → Pages → Build and deployment → Source : Deploy from a branch → Branch : main / (root) → Save**.
4. Après 1 à 2 minutes, l'application est disponible sur `https://VOTRE-COMPTE.github.io/gmao-clm/`.

> Un site GitHub Pages est toujours public : ne mettez jamais d'export de données (HTML ou JSON de sauvegarde) dans ce dépôt.

## 2. Reprendre vos données actuelles

Vos données saisies jusqu'ici se trouvent dans le navigateur où vous utilisiez l'aperçu Claude (elles ne sont pas encore dans Supabase).

1. Dans l'ancienne version : **Administration → Clôture mensuelle → Sauvegarder (JSON)**. Gardez le fichier.
2. Ouvrez la nouvelle adresse GitHub Pages → **Utiliser un compte local** (identifiant `admin`, mot de passe `Admin@2026`).
3. **Administration → Clôture mensuelle → Restaurer une sauvegarde** → choisissez le fichier JSON.
4. **Se déconnecter**, puis **se connecter avec votre compte de l'espace clinique** (e-mail + mot de passe Supabase).
   Vos données sont alors envoyées automatiquement dans Supabase.
5. Sur chaque autre appareil : ouvrez la même adresse et connectez-vous avec votre compte : les données arrivent seules.

## 3. Comptes du personnel de maintenance

Chaque personne a son propre compte (e-mail + mot de passe). Seuls les membres actifs du service Maintenance (S19) accèdent aux données.
**Administration → Espace clinique → Ajouter un compte** prépare les commandes à copier dans Supabase (création sécurisée).
Rôles : *Responsable de maintenance* → Administrateur de l'application ; *Suppléant* → Responsable ; *Agent* → Technicien.
La personne doit changer son mot de passe provisoire à la première connexion.

## 4. Signalement par tout le personnel (sans compte)

Lien à diffuser : `https://VOTRE-COMPTE.github.io/gmao-clm/?signaler`
(équipement, lieu, description, photo, urgence). **Signalements → Lien et affiche de signalement** génère une affiche imprimable avec QR code.
Les signalements arrivent chez la maintenance avec une alerte ; « Créer l'intervention » les transforme en ordre de travail.

## 5. Installer comme application sur l'ordinateur / présentation sur la télé

- Chrome ou Edge : icône « Installer » dans la barre d'adresse (ou menu ⋮ → *Installer GMAO CLM*). L'application s'ouvre dans sa propre fenêtre.
- **Mode présentation (TV)** (menu latéral, en bas) : plein écran, défilement automatique tableau de bord → alertes → statistiques → plan d'actions → signalements. Échap ou clic pour quitter.

## 6. Réglages de sécurité à faire dans Supabase (dashboard)

- **Authentication → Sign In / Providers → Email** : désactiver *Allow new users to sign up* (les comptes sont créés par l'administrateur).
- **Authentication → Policies (Password security)** : activer *Leaked password protection* et fixer une longueur minimale de mot de passe.
- Sauvegardes : faites la **sauvegarde JSON mensuelle** (Clôture mensuelle) ; vérifiez aussi la politique de sauvegarde de votre offre Supabase.

## 7. Limites à connaître

- Les données d'exploitation sont stockées dans un **document partagé versionné** (`gmao_state`) : tous les membres de la maintenance peuvent techniquement le lire et l'écrire ;
  les droits par module (consulter, créer, modifier, supprimer, valider) sont appliqués par l'interface.
  Vos tables relationnelles existantes (équipements, interventions, etc.) ne sont pas utilisées par cette version.
- Deux personnes qui modifient le même enregistrement en même temps : la dernière synchronisation l'emporte (un message le signale).
- Les signalements anonymes dépendent de la clé publique du projet : ils peuvent être spammés ; surveillez et rejetez les messages indésirables.
- Les photos sont réduites (≈ 800 px) avant envoi ; limite de 700 Ko par photo.

## Fichiers

| Fichier | Rôle |
|---|---|
| `index.html` | l'application complète (une seule page) |
| `manifest.webmanifest`, `sw.js`, `icon-*.png` | installation comme application + ouverture hors connexion |
| `supabase/migration_gmao_cloud.sql` | structure ajoutée à votre base (déjà appliquée) |
