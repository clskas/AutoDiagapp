# Reste à faire — AutoDiag

Checklist consolidée des travaux restants avant une mise en production complète et une validation terrain sans simulation.

**Références :** [`GUIDE_TEST.md`](GUIDE_TEST.md) · [`GUIDE_COMMERCIALISATION.md`](GUIDE_COMMERCIALISATION.md) · [`DEPLOYMENT.md`](DEPLOYMENT.md) · [`CAHIER_DES_CHARGES.md`](CAHIER_DES_CHARGES.md) · [`ADMIN_INTERFACE.md`](ADMIN_INTERFACE.md)

---

## A. Tests physiques (sans simulation)

Ces validations **nécessitent du matériel réel** (boîtier ELM327, véhicule OBD-II, Android). Le mode démo / mock OBD ne suffit pas.

### A.1 Matériel et environnement

| # | Tâche | Détail | Statut |
|---|-------|--------|--------|
| A1 | Achat boîtiers ELM327 v1.5 | Préférer marques certifiées ; budget ~20 unités (cahier §7) | ☐ |
| A2 | Rejeter contrefaçons | Éviter puces clone « v2.1 fake » ; documenter modèles validés | ☐ |
| A3 | Véhicule test | Port OBD-II accessible, véhicule **post-1996**, contact **ON** (moteur éteint OK pour DTC) | ☐ |
| A4 | Appairage Bluetooth Android | Appairer le boîtier dans **Réglages Android** *avant* l'app (pas seulement dans l'app) | ☐ |
| A5 | Réseau | Téléphone + PC sur même Wi‑Fi pour sync API (hors ligne OBD possible) | ☐ |

### A.2 Connexion OBD réelle (US-01)

| # | Critère d'acceptation | Mode démo OK ? | Statut |
|---|----------------------|----------------|--------|
| A6 | Connexion BT **< 30 s** après contact ON | Non | ☐ |
| A7 | Détection auto protocole (CAN, ISO 9141, KWP2000…) | Non | ☐ |
| A8 | Message d'erreur clair si boîtier incompatible | Partiel (UI existe) | ☐ |
| A9 | Reconnexion auto après coupure BT | Non | ☐ |
| A10 | Écran **Test ELM327** (`elm327_test_screen.dart`) validé sur vrai boîtier | Non — tests actuels partiellement simulés | ☐ |

### A.3 Lecture / effacement DTC (US-02, US-03, US-04)

| # | Test terrain | Mode démo OK ? | Statut |
|---|--------------|----------------|--------|
| A11 | Lire codes DTC réels du véhicule | Non | ☐ |
| A12 | Traduction + gravité vert/orange/rouge sur codes réels | Démo | ☐ terrain |
| A13 | Effacer DTC après réparation, vérifier non-réapparition | Non | ☐ |
| A14 | Alerte nouveau DTC en roulage (US-06) | Non | ☐ |

### A.4 Données live (US-07 à US-11)

| # | Test terrain | Mode démo OK ? | Statut |
|---|--------------|----------------|--------|
| A15 | PIDs réels en route : RPM, vitesse, temp., batterie | Non | ☐ |
| A16 | Rafraîchissement ≥ 1 Hz par paramètre | Non | ☐ |
| A17 | Alerte surchauffe > 100 °C / 108 °C (US-08) | Non | ☐ |
| A18 | Session enregistrée mécanicien (US-11) | Non | ☐ |

### A.5 Bêta terrain — 20 véhicules (cahier Phase 1)

| # | Tâche | Statut |
|---|-------|--------|
| A19 | Recruter 20 véhicules variés (Toyota, Peugeot, Renault, VW, Honda prioritaires) | ☐ |
| A20 | Protocole de test par véhicule (connexion, DTC, live, sync) | ☐ |
| A21 | Journal des incompatibilités / protocoles | ☐ |
| A22 | Retours mécaniciens pour valider précision diagnostic (> 85 % KPI) | ☐ |

### A.6 Limitations iOS

| # | Constat | Action |
|---|---------|--------|
| A23 | `flutter_bluetooth_serial` = **Android uniquement** | Documenté dans README |
| A24 | Pas d'OBD BT réel sur iOS | MockObdService / simulateur uniquement |
| A25 | BLE dédié ou accessoire MFi | Hors scope MVP ; à planifier Phase 2+ |
| A26 | Tests iOS | UI, auth Firebase, FCM — **sans** ELM327 réel |

### A.7 Matrice user stories : matériel vs démo

| US | Titre | Démo / mock suffisant | Matériel réel requis |
|----|-------|----------------------|----------------------|
| US-01 | Connexion OBD < 30 s | Non | **Oui** |
| US-02 | DTC traduits | Partiel (seed) | **Oui** pour validation véhicule |
| US-03 | Effacement DTC | Non | **Oui** |
| US-04 | Gravité panne | Oui (UI) | Terrain recommandé |
| US-05 | Mode avancé mécanicien | Partiel | **Oui** (PIDs bruts) |
| US-06 | Alerte nouveau DTC | Non | **Oui** |
| US-07 | Dashboard live | Partiel | **Oui** |
| US-08 | Alerte surchauffe | Non | **Oui** |
| US-09 | Batterie / alternateur | Partiel | **Oui** |
| US-10 | Jauges personnalisées | Oui | Non |
| US-11 | Session roulage | Non | **Oui** |
| US-12 | Score santé | Oui | Terrain recommandé |
| US-13 | Historique pannes | Oui | Terrain recommandé |
| US-14 | Export PDF | Oui | Non |
| US-15 | Rappels entretien | Oui | Non |
| US-16 | Comparaison modèle | Oui (données seed) | Non |
| US-17 | Compte mécanicien | Oui | Non |
| US-18 | Dossier client | Oui | Non |
| US-19 | Dashboard flotte | Oui (API) | Terrain pour sync réelle |
| US-20 | Alertes flotte FCM | Partiel (Firebase) | **Oui** pour bout en bout |
| US-21 | Rapport mensuel flotte | Oui | Non |
| US-22 | Alerte prédictive 2–4 sem. | Oui (stub ML) | **Oui** (30+ jours données) |
| US-23 | Probabilité panne future | Oui | Terrain long terme |
| US-24 | Pannes fréquentes région | Oui | Non |
| US-25 | Apprentissage habitudes | Non | **Oui** (long terme) |

---

## B. Mise en production

Checklist dérivée de l'état actuel du dépôt et des guides existants.

### B.1 Backend & infrastructure

| # | Tâche | Référence | Statut |
|---|-------|----------|--------|
| B1 | PostgreSQL + TimescaleDB (remplacer SQLite dev) | `docker-compose.yml`, `DEPLOYMENT.md` | ☐ |
| B2 | `SECRET_KEY` production (`openssl rand -hex 32`) | `backend/.env.example` | ☐ |
| B3 | `CORS_ORIGINS` restrictif (domaine prod uniquement) | `backend/.env.example` | ☐ |
| B4 | Déploiement VPS (Docker + nginx) | `docker-compose.prod.yml`, `deploy/` | ☐ |
| B5 | HTTPS / TLS (Certbot ou LB cloud) | `DEPLOYMENT.md` § TLS | ☐ |
| B6 | Domaine DNS → VPS | — | ☐ |
| B7 | FCM HTTP v1 — service account sur serveur | `backend/firebase-service-account.json` (non commité) | ☐ |
| B8 | Sauvegardes volume `pgdata` | `DEPLOYMENT.md` § Rollback | ☐ |
| B9 | Monitoring (health, logs, alertes disque/CPU) | — | ☐ |
| B10 | URL API prod dans app (flavor release, pas IP LAN) | README § Production | ☐ |

### B.2 CI/CD GitHub Actions

| # | Tâche | Détail | Statut |
|---|-------|--------|--------|
| B11 | CI actif (`ci.yml`) — Ruff, pytest, flutter analyze/test | Existe | ☑ |
| B12 | Deploy (`deploy.yml`) — image GHCR + APK artifact | Existe | ☑ |
| B13 | Créer environnement GitHub `production` + secrets VPS | `DEPLOYMENT.md` | ☐ |
| B14 | Activer `ENABLE_VPS_DEPLOY=true` | Variable dépôt | ☐ |
| B15 | Secrets : `DEPLOY_HOST`, `DEPLOY_USER`, `DEPLOY_SSH_KEY`, `DEPLOY_PATH`, `GHCR_DEPLOY_TOKEN` | `DEPLOYMENT.md` | ☐ |

### B.3 Google Play Store

| # | Tâche | Référence | Statut |
|---|-------|----------|--------|
| B16 | Compte développeur Google (25 $) | `GUIDE_COMMERCIALISATION.md` | ☐ |
| B17 | Keystore release + `signingReport` SHA-1 prod | README § Firebase | ☐ |
| B18 | Fiche store : description, captures, classification | — | ☐ |
| B19 | Politique de confidentialité — **URL publique** | Écran légal in-app | ☐ |
| B20 | CGU / disclaimer diagnostic indicatif | Cahier § risques | ☐ |
| B21 | Abonnements Play (`autodiag_mechanic_monthly`, etc.) | `GUIDE_COMMERCIALISATION.md` | ☐ |

### B.4 Apple App Store

| # | Tâche | Référence | Statut |
|---|-------|----------|--------|
| B22 | Mac + Xcode — build iOS | README § iOS | ☐ |
| B23 | Compte Apple Developer (99 $/an) | `GUIDE_COMMERCIALISATION.md` | ☐ |
| B24 | `GoogleService-Info.plist` prod dans `ios/Runner/` | Non commité ; voir `.example` | ☐ |
| B25 | Certificats, provisioning, Sign in with Apple | README | ☐ |
| B26 | APNs pour FCM iOS | Firebase Console | ☐ |
| B27 | App Privacy / nutrition labels | — | ☐ |
| B28 | In-App Purchases App Store Connect | `GUIDE_COMMERCIALISATION.md` | ☐ |

### B.5 Firebase production

| # | Tâche | Statut |
|---|-------|--------|
| B29 | Projet Firebase prod (séparé ou même projet avec apps release) | ☐ |
| B30 | `google-services.json` Android release (non commité) | ☐ |
| B31 | Auth Google + Apple providers activés | ☐ |
| B32 | Backend : `firebase-service-account.json` sur VPS | ☐ |

### B.6 Facturation & abonnements

| # | Tâche | Référence | Statut |
|---|-------|----------|--------|
| B33 | Package `in_app_purchase` + `SubscriptionScreen` | `GUIDE_COMMERCIALISATION.md` | ☑ (stub API + écran) |
| B34 | Endpoints `subscriptions/verify`, `status`, `webhook` | verify + me + plans implémentés ; webhook à faire | ☑ partiel |
| B35 | Validation serveur Google Play + Apple Server API | — | ☐ |
| B36 | Enforcement `subscription_tier` dans JWT / middleware | Bannière soft garage mécanicien | ☑ partiel |

### B.7 Légal & conformité

| # | Tâche | Statut |
|---|-------|--------|
| B37 | RGPD : consentement, droit effacement, DPA B2B flotte | ☐ |
| B38 | CGV / limitation responsabilité diagnostics prédictifs | ☐ |
| B39 | Page web politique confidentialité (lien stores) | ☐ |

### B.8 Panneau admin (futur)

| # | Tâche | Référence | Statut |
|---|-------|----------|--------|
| B40 | Spécification admin | `ADMIN_INTERFACE.md` | ☑ (doc) |
| B41 | Rôle `admin` + routes `/admin/*` | Implémenté (API + UI web) | ☑ |
| B42 | Dashboard React/Vue ou Retool MVP | UI vanilla JS à `/admin/` | ☑ (MVP) |

### B.9 Durcissement build mobile prod

| # | Tâche | Détail | Statut |
|---|-------|--------|--------|
| B43 | Désactiver cleartext HTTP (`usesCleartextTraffic`) | Dev seulement aujourd'hui | ☐ |
| B44 | Flavor prod : URL HTTPS fixe, pas de dialogue IP LAN | — | ☐ |
| B45 | ATS iOS : retirer exceptions HTTP LAN | `Info.plist` dev | ☐ |
| B46 | Retirer / masquer paramètres dev en release | Paramètres → Serveur API | ☐ |

### B.10 Synthèse priorités

```
Critique avant prod publique
├── B1–B7, B10, B13–B15  (infra + HTTPS + FCM)
├── B16–B21 ou B22–B28   (au moins un store)
├── B29–B32              (Firebase prod)
├── B37–B39              (légal)
└── B43–B46              (durcissement mobile)

Critique avant promesse OBD réelle
├── A1–A22               (tests terrain + bêta 20 véhicules)
└── A10                  (validation écran contrefaçon ELM327)

Post-MVP
├── B35, webhook subscriptions     (facturation stores réelle)
└── Analytics admin avancés
```

---

*Dernière mise à jour : Juin 2026 — à cocher au fil de l'avancement.*
