# Guide de test post-connexion — AutoDiag

Checklist en français pour valider l'application après une connexion réussie (Google, Apple ou email/mot de passe).

## Prérequis

- [ ] Backend démarré : `py -3 -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000`
- [ ] Téléphone et PC sur le **même réseau Wi‑Fi**
- [ ] URL API configurée (Paramètres → Serveur API ou dialogue au premier lancement)
- [ ] Test connexion OK depuis l'écran inscription/connexion

## 1. Connexion

- [ ] Se connecter via **email/mot de passe**, **Google** ou **Apple** (iOS recommandé pour Apple)
- [ ] Choisir le **type de compte** à l'inscription : Conducteur, Mécanicien pro ou Gestionnaire flotte
- [ ] Vérifier que l'écran **Connexion OBD** s'affiche après connexion

## 2. Connexion véhicule (simulateur)

- [ ] Sur l'écran **Connexion OBD-II**, sélectionner un appareil de la liste (mode démo)
- [ ] Appuyer sur **Connecter** — l'app passe au tableau de bord
- [ ] Sans ELM327 réel : le **simulateur / mock OBD** fournit des données de test

## 3. Tableau de bord (Accueil)

- [ ] Vérifier le **score santé**, température, batterie, DTC actifs
- [ ] Ouvrir les alertes DTC, maintenance ou prédictif si affichées
- [ ] Navigation barre du bas fonctionnelle

## 4. Écrans principaux

| Écran | À tester |
|-------|----------|
| **Live** | Capteurs temps réel, graphiques, valeurs mises à jour |
| **DTC** | Codes actifs, historique, descriptions |
| **Santé** | Score, tâches maintenance, recommandations |
| **Prédictif** | Anomalies IA, score prédictif |
| **Véhicule** | Profil véhicule, kilométrage |

## 5. Par rôle

### Conducteur (gratuit)

- [ ] Accès Accueil, Live, DTC, Santé, Prédictif
- [ ] Pas d'accès Garage pro / Flotte (selon spec)

### Mécanicien pro

- [ ] Accès **Garage** : dossiers clients, véhicules
- [ ] Badge **Pro** visible dans Paramètres → Compte

### Gestionnaire flotte

- [ ] Accès **Flotte** : alertes, véhicules multiples
- [ ] Notifications FCM (si Firebase configuré)

## 6. Paramètres

- [ ] Section **Compte** : nom, email, rôle affichés
- [ ] **Se déconnecter** : retour écran connexion, session effacée
- [ ] Modifier URL API, tester connexion backend
- [ ] Préférences : unités, thème, langue

## 7. Déconnexion et reconnexion

- [ ] Paramètres → **Se déconnecter** → confirmer
- [ ] Vérifier redirection vers écran **Connexion**
- [ ] Se reconnecter avec les mêmes identifiants

## Dépannage rapide

| Problème | Action |
|----------|--------|
| Données OBD vides | Utiliser le simulateur ; vérifier connexion Bluetooth (Android) |
| Erreur API | Paramètres → Tester la connexion ; vérifier `http://IP:8000/health` |
| Apple Sign-In échoue | Voir README section Firebase Apple ; préférer iOS ou Google |
| Overflow UI petit écran | Mettre à jour l'app ; tester en 320px / grande police système |

## Commandes de vérification

```powershell
cd auto_diag
flutter analyze lib/
```

```powershell
cd backend
py -3 -m pytest tests/ -q
```
