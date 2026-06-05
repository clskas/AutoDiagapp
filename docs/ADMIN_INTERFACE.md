# Interface d'administration — AutoDiag

**Statut :** conception / spécification — **aucune application web admin complète n'est construite à ce jour.**

Ce document décrit le périmètre prévu, la stack recommandée, l'existant technique et les écrans proposés pour guider la construction future du panneau d'administration.

---

## 1. Périmètre admin prévu

| Domaine | Objectif | Priorité |
|---------|----------|----------|
| **Gestion utilisateurs** | Lister, rechercher, suspendre, modifier rôle/tier ; support client | Haute |
| **Supervision flottes** | Vue globale des flottes, véhicules, alertes actives, dernière connexion | Haute |
| **Base DTC** | Importer, enrichir, publier mises à jour codes (marques, langues) | Haute |
| **Abonnements / facturation** | Tiers actifs, renouvellements, litiges, downgrade ; lien Play / App Store | Haute |
| **Analytics & KPIs** | Indicateurs du cahier des charges (section 9) : adoption, précision diagnostic, prévention, flottes, satisfaction, IA | Moyenne |
| **Feedback mécaniciens** | Validation des prédictions IA (`POST /api/v1/ml/feedback`) — agrégation et qualité modèle | Moyenne |
| **Configuration système** | CORS, FCM, seuils alertes, feature flags, maintenance | Moyenne |

### KPIs cibles (réf. `CAHIER_DES_CHARGES.md` §9)

| Indicateur | Cible |
|------------|-------|
| Véhicules diagnostiqués / mois | 50 à M3 / **500 à M12** |
| Taux diagnostic correct (validé mécanicien) | **> 85 %** |
| Pannes évitées grâce aux alertes | **> 30 %** |
| Flottes entreprises abonnées | **5 à M6 / 20 à M12** |
| Note moyenne stores | **≥ 4,2 / 5** |
| Précision modèle prédictif (Phase 3) | **> 78 %** |

---

## 2. Stack recommandée

### Option A — Intégrée (recommandée à terme)

| Couche | Technologie | Rôle |
|--------|-------------|------|
| API admin | **FastAPI** — routes `/api/v1/admin/*` | CRUD, stats, actions sensibles |
| Auth admin | JWT + rôle `admin` + 2FA (futur) | Super-utilisateur |
| Frontend | **React** ou **Vue** dashboard léger | Tableaux, graphiques, formulaires |
| Hébergement | Même VPS que le backend (`DEPLOYMENT.md`) | Sous-chemin `/admin` ou sous-domaine `admin.` |

Avantages : cohérence avec l'API existante, contrôle total, pas de coût SaaS.

### Option B — MVP rapide (no-code / low-code)

| Outil | Usage |
|-------|-------|
| **Retool** ou **Firebase Console** (lecture seule) | Prototyper listes utilisateurs, alertes, KPIs en quelques jours |
| **Swagger UI** (`/docs`) | Déjà disponible pour tests manuels des endpoints |

Avantages : livraison rapide pour une équipe réduite ; migration vers Option A quand le produit scale.

---

## 3. Ce qui existe aujourd'hui

### Documentation API interactive

- **URL :** `http://<host>:8000/docs` (OpenAPI / Swagger)
- Tous les endpoints publics et authentifiés sont testables manuellement.
- Pas d'interface graphique métier au-delà de Swagger.

### Rôles utilisateur (backend + mobile)

| Rôle stocké | Alias mobile | Description |
|-------------|--------------|-------------|
| `driver` | Conducteur | Diagnostic OBD, DTC, santé, prédictif basique |
| `mechanic` | Mécanicien pro | Garage, dossiers clients, export PDF |
| `fleet` | `fleet_manager` (normalisé à l'inscription) | Multi-véhicules, alertes FCM |

> **Rôle `admin` : non implémenté.** Le modèle `User.role` n'accepte que `driver`, `mechanic`, `fleet`. À ajouter : champ `admin`, middleware `require_admin`, routes dédiées. Voir §6.

### Endpoints backend exploitables par un futur admin

| Préfixe | Fonctionnalités |
|---------|-----------------|
| `/api/v1/auth` | Inscription, login, Firebase, profil (`/me`) |
| `/api/v1/vehicles` | CRUD véhicules, heartbeat |
| `/api/v1/dtc` | Lookup codes, compteur base |
| `/api/v1/diagnostics` | Analyse diagnostic |
| `/api/v1/ml` | Anomalies, prédictions, **feedback mécanicien** |
| `/api/v1/fleet` | Dashboard flotte, rapport mensuel |
| `/api/v1/mechanic` | Clients, véhicules, sessions diagnostic |
| `/api/v1/notifications` | Token FCM, alertes flotte, marquage lu |
| `/api/v1/sync` | Push / pull données hors ligne |
| `/api/v1/community` | Stats pannes communautaires |
| `/api/v1/partners` | Webhooks partenaires (stub) |

### Application mobile

- Écrans par rôle (Conducteur, Mécanicien, Flotte) — **pas d'écran admin**.
- Paramètres : URL API, compte, abonnement (placeholder).

---

## 4. Écrans proposés (wireframes textuels)

### 4.1 Tableau de bord — KPIs

```
┌─────────────────────────────────────────────────────────────────┐
│ AutoDiag Admin                              [Admin] [Déconnexion]│
├─────────────────────────────────────────────────────────────────┤
│ KPIs (période : [7j ▼])                                         │
│ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐│
│ │ Véhicules│ │ Users    │ │ Flottes  │ │ Précision│ │ Note app ││
│ │ diag/mois│ │ actifs   │ │ abonnées │ │ diag %   │ │ stores   ││
│ │   127    │ │   842    │ │    3     │ │  82 %    │ │  4,1/5   ││
│ └──────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────┘│
│                                                                 │
│ Graphique : diagnostics / jour (30 derniers jours)              │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ ▁▂▃▅▇█▇▅▃▂▁ ... (TimescaleDB / agrégats)                    │ │
│ └─────────────────────────────────────────────────────────────┘ │
│                                                                 │
│ Alertes récentes          │ Top DTC (7j)                        │
│ • Flotte X — P0420        │ P0300, P0171, P0420, ...           │
│ • Véhicule Y — surchauffe │                                     │
└─────────────────────────────────────────────────────────────────┘
```

**Données :** agrégats PostgreSQL/TimescaleDB, feedback ML, métriques stores (import manuel ou API).

---

### 4.2 Utilisateurs

```
┌─────────────────────────────────────────────────────────────────┐
│ Utilisateurs                    [Recherche email…] [+ Inviter]  │
├──────┬──────────────┬──────────┬────────────┬─────────┬────────┤
│ ID   │ Email        │ Rôle     │ Tier       │ Créé le │ Actions│
├──────┼──────────────┼──────────┼────────────┼─────────┼────────┤
│ 42   │ user@mail.fr │ driver   │ free       │ 01/06   │ ⋮      │
│ 17   │ garage@…     │ mechanic │ mechanic   │ 28/05   │ ⋮      │
│  3   │ fleet@…      │ fleet    │ fleet      │ 15/05   │ ⋮      │
└──────┴──────────────┴──────────┴────────────┴─────────┴────────┘
│ Filtres : [Rôle ▼] [Tier ▼] [Actif/Inactif]                     │
│ Actions ⋮ : Modifier rôle, Suspendre, Réinitialiser MDP, RGPD   │
└─────────────────────────────────────────────────────────────────┘
```

---

### 4.3 Flottes

```
┌─────────────────────────────────────────────────────────────────┐
│ Flottes                                                         │
├──────┬────────────────┬──────────┬────────────┬──────────────────┤
│ ID   │ Nom            │ Manager  │ Véhicules  │ Alertes actives  │
├──────┼────────────────┼──────────┼────────────┼──────────────────┤
│  1   │ Transport ABC  │ fleet@…  │ 24 / 500   │ 3 critiques      │
└──────┴────────────────┴──────────┴────────────┴──────────────────┘
│ Détail flotte → liste véhicules, scores santé, dernière sync    │
│ Boutons : Rapport mensuel PDF, Envoyer notif test FCM           │
└─────────────────────────────────────────────────────────────────┘
```

**API existante :** `GET /api/v1/fleet/dashboard`, `POST /api/v1/fleet/report/monthly`.

---

### 4.4 Véhicules (vue globale)

```
┌─────────────────────────────────────────────────────────────────┐
│ Véhicules (tous comptes)        [Filtre flotte ▼] [Score < 60]│
├──────┬────────────┬──────────┬──────────┬──────────┬───────────┤
│ ID   │ Immat.     │ Marque   │ Score    │ Dernière │ Propriétaire│
│      │            │          │ santé    │ connexion│             │
├──────┼────────────┼──────────┼──────────┼──────────┼───────────┤
│ 101  │ AB-123-CD  │ Toyota   │ 78       │ il y a 2h│ driver@…  │
└──────┴────────────┴──────────┴──────────┴──────────┴───────────┘
```

---

### 4.5 Alertes

```
┌─────────────────────────────────────────────────────────────────┐
│ Alertes système & flotte              [Non lues ▼] [Critique] │
├──────┬────────────┬──────────────┬──────────┬──────────────────┤
│ ID   │ Type       │ Véhicule     │ Sévérité │ Date             │
├──────┼────────────┼──────────────┼──────────┼──────────────────┤
│ 88   │ DTC        │ Véh. #101    │ orange   │ 05/06 14:32      │
│ 87   │ Température│ Véh. #55     │ rouge    │ 05/06 09:10      │
└──────┴────────────┴──────────────┴──────────┴──────────────────┘
```

**API existante :** `GET /api/v1/notifications/alerts`, `PATCH .../read`.

---

### 4.6 Abonnements

```
┌─────────────────────────────────────────────────────────────────┐
│ Abonnements (réf. GUIDE_COMMERCIALISATION.md)                   │
├────────────┬─────────────┬──────────────┬──────────┬────────────┤
│ Utilisateur│ Produit     │ Store        │ Expire   │ Statut     │
├────────────┼─────────────┼──────────────┼──────────┼────────────┤
│ garage@…   │ mechanic_mo │ Google Play  │ 01/07/26 │ actif      │
└────────────┴─────────────┴──────────────┴──────────┴────────────┘
│ Actions : Forcer tier, Voir reçu, Webhooks RTDN / Apple         │
│ **Endpoints à créer :** verify, status, webhook                 │
└─────────────────────────────────────────────────────────────────┘
```

---

### 4.7 Base DTC

```
┌─────────────────────────────────────────────────────────────────┐
│ Base codes DTC                    Total : 5 000+ (5 marques)    │
├──────────┬────────────┬─────────────────────────────────────────┤
│ Code     │ Marque     │ Titre / gravité                         │
├──────────┼────────────┼─────────────────────────────────────────┤
│ P0300    │ Toyota     │ Ratés cylindre multiples — orange       │
└──────────┴────────────┴─────────────────────────────────────────┘
│ [Importer JSON] [Publier vers mobile] [Historique versions]       │
│ Source actuelle : backend/data/dtc_seed.json                    │
└─────────────────────────────────────────────────────────────────┘
```

**API existante :** `GET /api/v1/dtc/lookup/{code}`, `GET /api/v1/dtc/count`.

---

### 4.8 Logs & audit

```
┌─────────────────────────────────────────────────────────────────┐
│ Journaux                                                        │
├─────────────────────────────────────────────────────────────────┤
│ Onglets : [API access] [Erreurs] [Déploiements] [Actions admin]│
│ Table : timestamp | niveau | route | user_id | message           │
│ Export CSV — rétention 90 jours                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## 5. Navigation proposée

```
Sidebar
├── 📊 Tableau de bord
├── 👥 Utilisateurs
├── 🚛 Flottes
├── 🚗 Véhicules
├── 🔔 Alertes
├── 💳 Abonnements
├── 📖 Base DTC
├── 🤖 Feedback IA (mécaniciens)
├── ⚙️ Configuration
└── 📋 Logs
```

---

## 6. Rôle `admin` — travail futur

| Tâche | Détail |
|-------|--------|
| Modèle | Ajouter `admin` à `User.role` ou table `admin_users` séparée |
| Auth | Dépendance FastAPI `require_admin` sur routes `/admin/*` |
| Sécurité | IP allowlist, 2FA, journalisation actions sensibles |
| Seed | Compte admin initial via script CLI (jamais en dur dans le code) |
| Mobile | Aucun accès admin depuis l'app Flutter |

**État actuel :** seuls `driver`, `mechanic`, `fleet` sont valides (`backend/app/routers/auth.py`).

---

## 7. Roadmap de construction suggérée

| Phase | Durée | Livrable |
|-------|-------|----------|
| 0 | 1 semaine | Rôle `admin` + routes lecture seule (users, alertes, DTC count) |
| 1 | 2 semaines | Dashboard KPIs basiques + liste utilisateurs |
| 2 | 2 semaines | Gestion DTC (import) + supervision flottes |
| 3 | 3 semaines | Abonnements (après implémentation billing) + logs |
| 4 | continu | Analytics avancés, feedback IA agrégé |

---

## 8. Références

- [`CAHIER_DES_CHARGES.md`](CAHIER_DES_CHARGES.md) — KPIs, user stories, module flotte
- [`GUIDE_COMMERCIALISATION.md`](GUIDE_COMMERCIALISATION.md) — tiers et facturation
- [`DEPLOYMENT.md`](DEPLOYMENT.md) — hébergement VPS, CI/CD
- [`RESTE_A_FAIRE.md`](RESTE_A_FAIRE.md) — checklist production et tests terrain

---

*Document de conception — Juin 2026. À mettre à jour lors de la première implémentation du panneau admin.*
