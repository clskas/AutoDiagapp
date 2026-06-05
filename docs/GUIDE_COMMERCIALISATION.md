# Guide de commercialisation — AutoDiag

Feuille de route pour monétiser l'application via abonnements, sans implémentation complète dans ce dépôt.

## Modèle économique proposé

| Tier | Rôle | Prix indicatif | Fonctionnalités |
|------|------|----------------|-----------------|
| **Conducteur** | `driver` | Gratuit | Diagnostic OBD, DTC, santé véhicule, prédictif basique |
| **Mécanicien Pro** | `mechanic` | ~9,99 €/mois | Garage, dossiers clients, export PDF, historique avancé |
| **Flotte Premium** | `fleet_manager` | ~29,99 €/mois | Multi-véhicules, alertes FCM, tableau de bord flotte |

Aligné sur le cahier des charges (`docs/CAHIER_DES_CHARGES.md`).

## Côté mobile (Flutter)

### Android — Google Play Billing

- Package recommandé : [`in_app_purchase`](https://pub.dev/packages/in_app_purchase)
- Créer des **abonnements** dans Google Play Console (Produit → Abonnements)
- IDs produits suggérés : `autodiag_mechanic_monthly`, `autodiag_fleet_monthly`
- Flux :
  1. Utilisateur achète dans l'app
  2. L'app envoie le `purchaseToken` au backend
  3. Backend valide via Google Play Developer API
  4. Backend met à jour le rôle / `subscription_tier` de l'utilisateur

### iOS — StoreKit

- Même package `in_app_purchase` (wrapper StoreKit 2)
- Créer les abonnements dans **App Store Connect**
- Configurer **App Store Server Notifications** (webhooks) pour renouvellements et annulations
- Valider les reçus côté backend (App Store Server API)

### UI (stub actuel)

- Paramètres → section **Abonnement** : « Abonnement Pro — bientôt disponible »
- À implémenter : `SubscriptionScreen` avec liste des offres, bouton « S'abonner », état actuel

## Côté backend (FastAPI)

### Endpoints suggérés (à créer)

```
POST /api/v1/subscriptions/verify     # Valide achat Google/Apple
GET  /api/v1/subscriptions/status     # Tier actif, date d'expiration
POST /api/v1/subscriptions/webhook    # Google RTDN / Apple Server Notifications
```

### Modèle de données (stub)

```python
# user.subscription_tier: "free" | "mechanic" | "fleet"
# user.subscription_expires_at: datetime | null
# subscription_receipts: store, product_id, token, validated_at
```

### Validation

- **Google** : `androidpublisher.googleapis.com` avec compte de service
- **Apple** : App Store Server API + vérification JWS des transactions
- Ne jamais faire confiance au client seul — toujours valider côté serveur

## Publication stores

### Google Play

- [ ] Compte développeur (25 $ unique)
- [ ] Politique de confidentialité (URL publique — écran légal présent dans l'app)
- [ ] Conditions d'utilisation
- [ ] Captures d'écran, description, classification contenu
- [ ] Signing release (keystore)
- [ ] Déclarer abonnements et essai gratuit si applicable

### Apple App Store

- [ ] Compte Apple Developer (99 $/an) — **requis aussi pour Apple Sign-In OAuth Android**
- [ ] App Privacy (nutrition labels)
- [ ] Politique de confidentialité
- [ ] In-App Purchases configurés dans App Store Connect
- [ ] Review guidelines : diagnostic auto = disclaimer « indicatif, pas substitut mécanicien »

## Aspects légaux

- **RGPD** : consentement, droit à l'effacement, DPA si B2B flotte
- **CGU / CGV** : limiter responsabilité sur diagnostics prédictifs
- **Remboursements** : gérés par Google/Apple selon leurs politiques
- **Facturation B2B flotte** : option facturation hors store pour entreprises (Stripe + portail web)

## Roadmap d'implémentation

| Phase | Durée estimée | Livrables |
|-------|---------------|-----------|
| 1. Design produit | 1 semaine | IDs produits, prix, essai 7 jours |
| 2. Play + App Store setup | 1–2 semaines | Produits créés, sandbox test |
| 3. Backend verify | 2 semaines | Endpoints + webhooks |
| 4. Flutter IAP UI | 1–2 semaines | SubscriptionScreen, restore purchases |
| 5. Enforcement rôles | 1 semaine | Middleware JWT vérifie `subscription_tier` |
| 6. Prod + monitoring | 1 semaine | Alertes échec renouvellement, downgrade gracieux |

## Ressources

- [Google Play Billing](https://developer.android.com/google/play/billing)
- [Apple In-App Purchase](https://developer.apple.com/in-app-purchase/)
- [in_app_purchase (Flutter)](https://pub.dev/packages/in_app_purchase)
- Firebase Auth (déjà intégré) reste indépendant de la facturation

## État actuel du dépôt

- Authentification et rôles (`driver`, `mechanic`, `fleet_manager`) : **implémentés**
- Facturation in-app : **non implémentée** (placeholder Paramètres)
- Backend subscription : **non implémenté** — voir endpoints ci-dessus pour démarrer
