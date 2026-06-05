# AutoDiag

![CI](https://github.com/clskas/AutoDiagapp/actions/workflows/ci.yml/badge.svg)

Application de diagnostic automobile **OBD-II** + IA — conducteurs, mécaniciens et gestionnaires de flotte.

## Structure du dépôt

| Dossier | Description |
|---------|-------------|
| `docs/CAHIER_DES_CHARGES.md` | Spécification fonctionnelle complète (FR) |
| `docs/DEPLOYMENT.md` | CI/CD, secrets GitHub, déploiement VPS |
| `docs/ADMIN_INTERFACE.md` | Conception panneau admin (KPIs, écrans, rôle `admin`) |
| `docs/RESTE_A_FAIRE.md` | Checklist tests terrain ELM327 et mise en production |
| `mobile/` | Junction → application Flutter (`auto_diag/`) |
| `auto_diag/` | Code source Flutter 3.x |
| `backend/` | API Python FastAPI + moteur diagnostic / ML |
| `docker-compose.yml` | PostgreSQL + TimescaleDB (optionnel) + backend |

## Prérequis

- Flutter 3.x SDK
- Python 3.12+ (`py -3`)
- (Optionnel) Docker pour PostgreSQL
- (Optionnel) Boîtier **ELM327 v1.5** Bluetooth pour tests réels

## Backend (FastAPI)

```powershell
cd backend
py -3 -m pip install -r requirements.txt
py -3 scripts/generate_dtc_seed.py
py -3 -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

- Documentation interactive : http://127.0.0.1:8000/docs
- Santé : http://127.0.0.1:8000/health
- **Panneau admin** : http://127.0.0.1:8000/admin/

### Premier compte administrateur

En développement, créez un admin via le script CLI (recommandé) :

```powershell
cd backend
py -3 scripts/create_admin.py admin@example.com VotreMotDePasse "Admin AutoDiag"
```

Alternative (bootstrap dev uniquement) : définir `ALLOW_ADMIN_REGISTER=true` dans `backend/.env`, puis :

```powershell
curl.exe -X POST http://127.0.0.1:8000/api/v1/auth/register -H "Content-Type: application/json" -d "{\"email\":\"admin@example.com\",\"password\":\"secret\",\"role\":\"admin\"}"
```

**Ne jamais activer `ALLOW_ADMIN_REGISTER` en production.**

Connectez-vous sur http://127.0.0.1:8000/admin/ avec l'email et le mot de passe admin.

### Tests API

```powershell
cd backend
py -3 -m pytest tests/ -q
```

### Docker (PostgreSQL + TimescaleDB)

```powershell
docker compose up -d postgres
# Puis DATABASE_URL=postgresql://autodiag:autodiag@localhost:5432/autodiag
```

## Application mobile (Flutter)

```powershell
cd auto_diag
flutter pub get
flutter run
```

### Connexion API (inscription / connexion)

Sur un **téléphone physique**, `127.0.0.1` pointe vers le téléphone lui-même — pas vers votre PC. Le backend doit être joignable via l’**IP LAN** de la machine qui exécute uvicorn.

1. Démarrer le backend sur toutes les interfaces :
   ```powershell
   cd backend
   py -3 -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
   ```
2. Utiliser l’IP LAN du PC (ex. `192.168.1.64`) — même réseau Wi‑Fi que le téléphone.
3. Au **premier lancement** sur Android/iOS, l’app propose de confirmer l’URL du serveur.
4. Modifier plus tard : **Paramètres → Serveur API** (défaut mobile : `http://192.168.1.64:8000`).

**Dépannage inscription**

| Symptôme | Cause probable | Action |
|----------|----------------|--------|
| « Impossible de joindre le serveur API » | Backend arrêté ou mauvaise IP | Vérifier `http://IP:8000/health` depuis le navigateur du téléphone ; bouton **Tester la connexion** sur l'écran inscription |
| Timeout / connexion refusée | PC et téléphone sur des réseaux différents | Même Wi‑Fi ; désactiver l’isolation AP du routeur |
| HTTP bloqué (Android) | Cleartext désactivé | `usesCleartextTraffic` est activé en dev dans `AndroidManifest.xml` |
| 400 « Email déjà utilisé » | Compte existant | Se connecter ou utiliser un autre email |

En dev, définir `CORS_ORIGINS=*` dans `backend/.env` (voir `.env.example`).

### iOS (build sur Mac)

L’app Flutter est configurée pour iOS 13+ (`ios/Podfile`, `IPHONEOS_DEPLOYMENT_TARGET = 13.0`).

```bash
cd auto_diag
flutter pub get
cd ios && pod install && cd ..
flutter run -d ios   # simulateur ou iPhone branché
```

**Prérequis utilisateur**

| Élément | Action |
|---------|--------|
| Mac avec Xcode | Obligatoire pour compiler/signer iOS |
| `GoogleService-Info.plist` | Firebase Console → app iOS, bundle `com.autodiag.autoDiag` → placer dans `ios/Runner/` (voir `GoogleService-Info.plist.example`) |
| Certificats / provisioning | Compte Apple Developer pour appareil réel et App Store |
| Bluetooth OBD réel | **Non supporté sur iOS** (`flutter_bluetooth_serial` = Android) ; l’app utilise le **mode simulateur** (MockObdService) pour tests sans matériel |

Permissions déjà déclarées dans `Info.plist` : Bluetooth, notifications, réseau local, ATS pour HTTP LAN en dev.

### Guides complémentaires

| Document | Contenu |
|----------|---------|
| [`docs/GUIDE_TEST.md`](docs/GUIDE_TEST.md) | Checklist post-connexion (simulateur OBD, Live, DTC, rôles) |
| [`docs/GUIDE_COMMERCIALISATION.md`](docs/GUIDE_COMMERCIALISATION.md) | Abonnements Play Store / App Store, tiers, roadmap |
| [`docs/ADMIN_INTERFACE.md`](docs/ADMIN_INTERFACE.md) | Spécification interface d'administration (wireframes, stack) |
| [`docs/RESTE_A_FAIRE.md`](docs/RESTE_A_FAIRE.md) | Tests physiques sans simulation + checklist production |

### Connexion Google et Apple (Firebase Auth)

L'app utilise **Firebase Authentication** côté mobile, puis échange le token Firebase contre un JWT backend (`POST /api/v1/auth/firebase`).

**Firebase Console** (projet existant) :

1. **Authentication → Sign-in method** : activer **Google** et **Apple**.
2. **Android — Google** : ajouter l'empreinte **SHA-1** du certificat de signature :
   ```powershell
   cd auto_diag/android
   ./gradlew signingReport
   ```
   Copier la ligne `SHA1` du variant `debug` (dev) et `release` (prod) dans Firebase → Paramètres du projet → Vos applications Android.
   Alternative : `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`
3. Vérifier que `google-services.json` est dans `auto_diag/android/app/` (déjà présent si FCM configuré).
4. **iOS — Google** : `GoogleService-Info.plist` dans `ios/Runner/`.
5. **iOS — Apple** : dans Xcode → target **Runner** → **Signing & Capabilities** → **+ Capability** → **Sign in with Apple**. Bundle ID : `com.autodiag.autoDiag`.
6. **Android — Apple** (flux OAuth Firebase, plus complexe) :
   - Compte **Apple Developer** payant requis
   - [Apple Developer](https://developer.apple.com/account) → **Identifiers** → créer un **Services ID** (ex. `com.autodiag.signin`)
   - Activer **Sign in with Apple** sur ce Services ID
   - **Domains** : `votre-projet-id.firebaseapp.com`
   - **Return URL** : `https://votre-projet-id.firebaseapp.com/__/auth/handler`
   - Firebase Console → Authentication → Apple → renseigner **Services ID**, **Team ID**, **Key ID** et téléverser la clé `.p8`
   - Sans cette config, l'app affiche un dialogue explicatif avec les étapes (bouton Apple conservé)
7. **Backend** : le même fichier `backend/firebase-service-account.json` sert pour FCM et la vérification des tokens (`firebase-admin`).

**Comportement app**

| Plateforme | Google | Apple |
|------------|--------|-------|
| Android | Bouton visible | Bouton visible (flux web Firebase ; iOS recommandé) |
| iOS | Bouton visible | Bouton visible (natif) |

Sans Firebase configuré, les boutons affichent un message d'erreur explicite ; email/mot de passe reste disponible.

**Test connexion Google / Apple (dev)**

1. **Redémarrer le backend** avec le code à jour (sinon `POST /api/v1/auth/firebase` renvoie 404) :
   ```powershell
   cd backend
   py -3 -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
   ```
2. Vérifier depuis le PC :
   ```powershell
   curl.exe http://127.0.0.1:8000/health
   # doit inclure "firebase_auth": true
   curl.exe -X POST http://127.0.0.1:8000/api/v1/auth/firebase -H "Content-Type: application/json" -d "{\"id_token\":\"test\"}"
   # doit renvoyer 401 (token invalide), pas 404
   ```
3. Sur le téléphone (même Wi‑Fi) : ouvrir `http://IP_DU_PC:8000/health` dans le navigateur.
4. Dans l'app : **Inscription** → **Tester la connexion** → doit afficher « Connexion OK ».
5. Placer `backend/firebase-service-account.json` (Firebase Console → Comptes de service) puis redémarrer uvicorn.
6. **Continuer avec Google** : choisir un compte ; le rôle sélectionné (Conducteur / Mécanicien / Flotte) est envoyé au backend à la création du compte.
7. **Continuer avec Apple** : iOS natif ; Android via Firebase (activer Apple dans Firebase Console).

| Symptôme | Cause probable | Action |
|----------|----------------|--------|
| « Backend obsolète — endpoint … absent » | Ancien uvicorn sans route `/auth/firebase` | Arrêter l'ancien processus sur le port 8000 et relancer uvicorn |
| « Firebase non configuré sur le serveur » | `firebase-service-account.json` manquant | Copier le JSON dans `backend/` (voir `.env.example`) |
| 401 token Firebase | SHA-1 Android / config Firebase | Voir section Firebase ci-dessus |
| « Apple Sign-In n'est pas activé » | Provider Apple désactivé ou Services ID manquant (Android) | Firebase → Apple → Activer ; sur Android, configurer Services ID + OAuth (voir § Android — Apple) |

**Nouvelle base SQLite locale (backend dev)** : les colonnes `auth_provider` et `firebase_uid` sont ajoutées automatiquement au démarrage. Pour une base existante, redémarrer uvicorn une fois.

### Notifications push (FCM)

L'app intègre `firebase_messaging` (token réel sur Android/iOS). Pour les alertes flotte en production :

1. Créer un projet Firebase et placer :
   - `google-services.json` dans `auto_diag/android/app/` (ne pas committer)
   - `GoogleService-Info.plist` dans `auto_diag/ios/Runner/` (ne pas committer ; modèle : `GoogleService-Info.plist.example`)
2. Côté backend, utiliser l'API **FCM HTTP v1** :
   - Copier le service account JSON dans `backend/firebase-service-account.json` (ne pas committer)
   - Définir `FCM_SERVICE_ACCOUNT_PATH` (par défaut `firebase-service-account.json`) dans `backend/.env`
   - (Optionnel) définir `FCM_PROJECT_ID` si vous ne voulez pas le lire depuis le JSON

**Sans Firebase** (desktop, tests), l'app conserve `flutter_local_notifications` et un token local `local-…` ; les alertes restent disponibles via `GET /api/v1/notifications/alerts`.

Sans matériel OBD, l'app utilise **MockObdService** (Windows/desktop) ou le simulateur intégré. Sur Android/iOS, **ObdElm327Service** tente une connexion Bluetooth réelle.

### Analyse statique

```powershell
cd auto_diag
flutter analyze
```

### Build APK release

```powershell
flutter build apk --release
```

## Base DTC (5 000+ codes)

Générée par `backend/scripts/generate_dtc_seed.py` → `backend/data/dtc_seed.json` et `auto_diag/assets/data/dtc_seed.json` (5 marques : Toyota, Peugeot, Renault, VW, Honda).

## Fonctionnalités par epic

Voir le tableau de statut des 25 user stories dans la synthèse du dépôt / cahier des charges section 10.

## CI/CD (GitHub Actions)

| Workflow | Déclencheur | Rôle |
|----------|-------------|------|
| [`.github/workflows/ci.yml`](.github/workflows/ci.yml) | Push / PR → `main`, `develop` | Ruff + pytest backend, `flutter analyze` + tests |
| [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) | Push → `main`, tags `v*` | Image GHCR, APK release, déploiement VPS optionnel |

Configuration complète (secrets, VPS, SSL, FCM) : [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md).

Pour activer le déploiement automatique sur votre serveur : créer l'environnement GitHub `production`, renseigner les secrets (`DEPLOY_HOST`, `DEPLOY_USER`, `DEPLOY_SSH_KEY`, `DEPLOY_PATH`, `GHCR_DEPLOY_TOKEN`), puis définir la variable `ENABLE_VPS_DEPLOY=true`.

## Production — écarts restants

| Domaine | Statut | Action requise |
|---------|--------|----------------|
| Inscription / API mobile | Corrigé (URL LAN configurable) | Déployer backend HTTPS en prod ; remplacer IP LAN par URL prod |
| Tests ELM327 terrain | Partiel (Android BT) | Valider sur véhicules réels avec ELM327 v1.5 |
| iOS OBD Bluetooth | Non supporté | BLE dédié ou accessoire MFi (hors scope actuel) ; mock OK |
| Firebase iOS | Config manuelle | Télécharger `GoogleService-Info.plist` |
| Backend prod | Dev / Docker local | PostgreSQL, `SECRET_KEY`, HTTPS, `CORS_ORIGINS` restrictif |
| FCM prod | Optionnel | Service account JSON sur le serveur |
| Play Store / App Store | Non publié | Signing, listings, captures, politique de confidentialité (écran légal présent) |
| Base DTC | Seed 5 marques | Extension marques / mises à jour serveur |

## Avertissement

Les diagnostics et prédictions sont **indicatifs**. Consultez toujours un mécanicien qualifié pour les réparations critiques.
