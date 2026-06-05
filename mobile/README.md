# AutoDiag

Application Flutter de diagnostic OBD-II intelligent (FR/EN) avec connexion ELM327, mode démo, codes défaut, santé véhicule et IA prédictive.

## Interface par rôle

L'application adapte la navigation et le contenu selon le profil utilisateur : **Conducteur** (accueil, live, codes, santé), **Mécanicien Pro** (+ garage/dossiers, outils avancés, communauté), **Gestionnaire flotte** (+ tableau de bord flotte et alertes). Les écrans restreints redirigent vers l'accueil avec un message explicite.

## Démarrage

```bash
cd auto_diag
flutter pub get
flutter run
```

Configurez l'URL API backend au premier lancement (ou dans Paramètres). Voir `backend/.env.example` pour le serveur.
