# AutoDiag — Cahier des charges

**Application de diagnostic automobile OBD-II**

| Attribut | Valeur |
|----------|--------|
| Version | 1.0 |
| Date | Juin 2026 |
| Statut | Draft initial |
| Auteur | Chargé R&I |
| Domaine | Automobile / IA / Mobile |

---

## 1. Contexte et problématique

### 1.1 Contexte général

En Afrique subsaharienne et dans de nombreux pays en développement, le parc automobile est principalement composé de véhicules d'occasion importés d'Europe, d'Asie ou d'Amérique. Ces véhicules, souvent âgés de **10 à 20 ans**, sont sujets à des pannes fréquentes. Les conducteurs manquent généralement de moyens pour diagnostiquer eux-mêmes les problèmes, ce qui entraîne des réparations tardives, coûteuses et parfois dangereuses.

### 1.2 Problèmes identifiés

- Les voyants du tableau de bord restent incompris par la majorité des conducteurs
- Le diagnostic chez un mécanicien coûte cher et prend du temps
- Les pannes ignorées conduisent à des défaillances graves (moteur, freins, direction)
- Les gestionnaires de flottes n'ont aucune visibilité sur l'état mécanique de leurs véhicules
- Les mécaniciens locaux manquent d'outils de diagnostic professionnels abordables

### 1.3 Solution proposée — AutoDiag

**AutoDiag** est une application mobile connectée à un boîtier **OBD-II (ELM327)** qui permet à tout utilisateur — **conducteur**, **mécanicien** ou **gestionnaire de flotte** — de :

- Lire et interpréter les pannes du véhicule
- Afficher les paramètres en temps réel
- Anticiper les défaillances grâce à un moteur de diagnostic intelligent et à la maintenance prédictive par **IA**

**Cibles utilisateurs :** conducteurs, mécaniciens, gestionnaires de flotte.

**Proposition de valeur :** diagnostic accessible, interprétation en langage simple, alertes précoces, rapports exportables, module professionnel et prédictif à faible coût, adapté au parc automobile local.

---

## 2. Objectifs du projet

| Code | Objectif | Priorité |
|------|----------|----------|
| OB-01 | Permettre la lecture et l'interprétation des codes DTC en langage simple | CRITIQUE |
| OB-02 | Afficher les paramètres véhicule en temps réel (RPM, température, tension…) | CRITIQUE |
| OB-03 | Alerter l'utilisateur avant qu'une panne mineure ne devienne critique | HAUTE |
| OB-04 | Produire des rapports de santé véhicule exportables (PDF) | HAUTE |
| OB-05 | Fournir un module professionnel pour mécaniciens et gestionnaires de flotte | HAUTE |
| OB-06 | Intégrer un moteur IA de maintenance prédictive | MOYENNE |
| OB-07 | Constituer une base de données communautaire de pannes par modèle/marque | MOYENNE |

---

## 3. Périmètre fonctionnel

### Phase 1 — MVP (Mois 1-3)

| Code | Fonctionnalité | Description | Priorité |
|------|----------------|-------------|----------|
| F-01 | Connexion OBD-II | Appairage Bluetooth/WiFi avec boîtier ELM327 v1.5 | CRITIQUE |
| F-02 | Lecture codes DTC | Affichage et traduction des codes de panne actifs | CRITIQUE |
| F-03 | Effacement des codes | Réinitialisation des codes DTC après réparation | CRITIQUE |
| F-04 | Tableau de bord live | Jauges temps réel : RPM, vitesse, temp., batterie | CRITIQUE |
| F-05 | Niveau de gravité | Codage couleur : Vert / Orange / Rouge par panne | HAUTE |
| F-06 | Fiche véhicule | Profil : marque, modèle, année, immatriculation | HAUTE |

### Phase 2 — Extension (Mois 4-6)

| Code | Fonctionnalité | Description | Priorité |
|------|----------------|-------------|----------|
| F-07 | Score santé | Indice global de santé du véhicule (0-100) | HAUTE |
| F-08 | Rapport PDF | Export du diagnostic complet pour le mécanicien | HAUTE |
| F-09 | Rappels entretien | Alertes vidange, filtres, courroie selon kilométrage | HAUTE |
| F-10 | Historique pannes | Journal de toutes les pannes détectées | HAUTE |
| F-11 | Mode mécanicien | Accès aux paramètres avancés et capteurs bruts | MOYENNE |
| F-12 | Multi-véhicules | Gestion de plusieurs véhicules dans un compte | MOYENNE |

### Phase 3 — Maturité IA (Mois 7-12)

| Code | Fonctionnalité | Description | Priorité |
|------|----------------|-------------|----------|
| F-13 | IA prédictive | Détection d'anomalies avant apparition du voyant | HAUTE |
| F-14 | Dashboard flotte | Tableau de bord multi-véhicules pour entreprises | HAUTE |
| F-15 | Marketplace garages | Mise en relation avec mécaniciens partenaires | MOYENNE |
| F-16 | Base communautaire | Pannes fréquentes par modèle via retours utilisateurs | MOYENNE |
| F-17 | API partenaires | Intégration assureurs, loueurs, gestionnaires de flotte | BASSE |

---

## 4. Architecture technique

### 4.1 Stack technologique

| Couche | Technologie | Justification |
|--------|-------------|---------------|
| Hardware OBD-II | Boîtier **ELM327 v1.5** Bluetooth | Standard universel, < 10 $, compatible ~99 % des véhicules post-1996 |
| Frontend mobile | **Flutter 3.x** (Android prioritaire) | Multiplateforme, Bluetooth natif, UI performante |
| Communication OBD | **AT Commands** (ELM327) | Standard universel pour interrogation ECU |
| Backend API | **Python + FastAPI** | Idéal ML/IA, async, documentation auto (OpenAPI) |
| Base de données | **PostgreSQL + TimescaleDB** | Relationnel + séries temporelles capteurs |
| IA / ML | **scikit-learn + TensorFlow Lite** | Anomalies serveur ; modèle léger embarqué mobile |
| Base DTC | Open-source + enrichissement communautaire | 15 000+ codes référencés, multilingue |
| Hébergement | VPS local + CDN | Faible latence, souveraineté des données |
| Notifications | **Firebase FCM** | Alertes temps réel pour pannes critiques |

### 4.2 Protocoles OBD-II supportés

| Protocole | Véhicules concernés | Priorité support |
|-----------|---------------------|------------------|
| CAN Bus (ISO 15765) | Toyota, Peugeot, Renault post-2008 | **CRITIQUE** |
| ISO 9141-2 | Honda, Toyota, Chrysler 1996-2004 | **HAUTE** |
| KWP2000 (ISO 14230) | Volkswagen, BMW, Mercedes 1996-2006 | **HAUTE** |
| SAE J1850 PWM | Ford USA post-1996 | MOYENNE |
| SAE J1850 VPW | GM (Chevrolet, GMC) post-1996 | MOYENNE |

### 4.3 Flux de données

```
Capteurs ECU → Port OBD-II → Boîtier ELM327 → Bluetooth → App Flutter
    → Backend Python → Moteur IA → Diagnostic → Utilisateur
```

- Stockage **local (SQLite)** sur mobile
- **Synchronisation** avec le serveur dès qu'une connexion est disponible
- Fonctionnement **partiel hors ligne** garanti

---

## 5. Moteur de diagnostic et IA

### 5.1 Niveaux d'intelligence

| Niveau | Nom | Technologie | Phase |
|--------|-----|-------------|-------|
| Niveau 1 | Règles expertes | Base DTC + seuils paramétrés (Python) | MVP — Phase 1 |
| Niveau 2 | Détection d'anomalies | Isolation Forest / Autoencoder sur séries temporelles | Phase 2 |
| Niveau 3 | Maintenance prédictive | LSTM / Random Forest — prédiction panne à 30 jours | Phase 3 |

### 5.2 Paramètres surveillés (PIDs OBD-II)

| PID | Paramètre | Seuil normal | Alerte |
|-----|-----------|--------------|--------|
| 0x05 | Température liquide refroidissement | 70-95 °C | > 105 °C = **CRITIQUE** |
| 0x0C | Régime moteur (RPM) | 600-6000 RPM | < 500 ou > 6500 = ALERTE |
| 0x0D | Vitesse véhicule | 0-200 km/h | Cohérence avec RPM |
| 0x2F | Niveau carburant | 10-100 % | < 10 % = ATTENTION |
| 0x42 | Tension batterie | 12,4-14,8 V | < 12 V ou > 15 V = ALERTE |
| 0x5C | Température huile moteur | 80-120 °C | > 130 °C = **CRITIQUE** |
| 0x46 | Température air ambiant | Référence | Écart > 20 °C avec norme |
| 0x0B | Pression collecteur admission | Selon charge | Anomalie = capteur MAP |

---

## 6. Planning et phases

| Phase | Période | Livrables clés | Nb sprints |
|-------|---------|----------------|------------|
| Phase 0 — Recherche | Semaines 1-3 | Achat ELM327, tests protocoles, benchmark, interviews terrain | 1,5 |
| Phase 1 — MVP | Mois 1-3 | Connexion OBD, lecture DTC, dashboard live, bêta 20 véhicules | 6 |
| Phase 2 — Extension | Mois 4-6 | Score santé, PDF, historique, module mécanicien, 100 véhicules | 6 |
| Phase 3 — IA | Mois 7-12 | Prédictif, flotte, marketplace, API, déploiement commercial | 12 |

**Note de vélocité :** le MVP (Epics 1 et 2, ~58 points) peut être livré en **3 sprints de 2 semaines** avec une équipe de 2 développeurs (vélocité ~20 pts/sprint). L'Epic 5 nécessite au minimum **3 mois de collecte terrain** avant entraînement efficace du modèle prédictif.

---

## 7. Budget estimatif

| Poste | Type | Estimation (USD) |
|-------|------|------------------|
| Hardware (boîtiers ELM327 × 20 pour tests) | Ponctuel | 200 – 400 |
| Développement mobile Flutter | 3 mois | 6 000 – 15 000 |
| Développement backend Python/IA | 3 mois | 5 000 – 12 000 |
| Design UX/UI | 1 mois | 1 500 – 4 000 |
| Base de données DTC (licence ou enrichissement) | Ponctuel | 500 – 2 000 |
| Infrastructure serveur (12 mois) | Récurrent | 600 – 1 500 / an |
| Tests terrain (carburant, mécaniciens partenaires) | Ponctuel | 500 – 1 500 |
| Marketing et lancement | Ponctuel | 1 000 – 3 000 |
| **TOTAL** | | **15 300 – 39 400** |

---

## 8. Analyse des risques

| Risque | Probabilité | Impact | Mitigation |
|--------|-------------|--------|------------|
| Incompatibilité véhicules anciens (pré-1996) | HAUTE | HAUTE | Mode diagnostic alternatif, base élargie, tests terrain préalables |
| Faux diagnostic — mauvaise interprétation DTC | MOYENNE | CRITIQUE | Disclaimer légal, niveaux de confiance affichés, validation mécanicien |
| Boîtiers ELM327 contrefaits (chipset clone) | HAUTE | HAUTE | Recommander marques certifiées, tests de compatibilité intégrés |
| Faible adoption mécaniciens traditionnels | MOYENNE | HAUTE | Formation, démo gratuite, ambassadeurs garages partenaires |
| Fuite de données véhicule (position, usage) | BASSE | HAUTE | Chiffrement, politique confidentialité claire, opt-in explicite |
| Concurrence apps internationales (Torque Pro) | MOYENNE | MOYENNE | Localisation, langues locales, base DTC adaptée au parc africain |

---

## 9. Indicateurs de succès (KPIs)

| Dimension | Indicateur | Cible |
|-----------|------------|-------|
| Adoption | Véhicules diagnostiqués / mois | 50 à M3 / **500 à M12** |
| Précision | Taux de diagnostic correct (validé mécanicien) | **> 85 %** |
| Prévention | Pannes évitées grâce aux alertes précoces | **> 30 %** des alertes |
| Flotte | Nombre de flottes entreprises abonnées | **5 à M6 / 20 à M12** |
| Satisfaction | Note moyenne utilisateurs (stores) | **≥ 4,2 / 5** |
| IA | Précision du modèle prédictif (Phase 3) | **> 78 %** |

---

## 10. User stories — Backlog produit

**Format :** En tant que [rôle], je veux [action], afin de [bénéfice].  
**Estimation :** Fibonacci (1-13 points).

### EPIC 1 — Connexion et lecture OBD-II (29 pts, CRITIQUE)

| ID | En tant que… | Je veux… | Afin de… | Priorité | Pts |
|----|--------------|----------|----------|----------|-----|
| US-01 | Conducteur | connecter l'app à mon boîtier OBD-II via Bluetooth en moins de 30 secondes | commencer le diagnostic sans manipulation technique complexe | CRITIQUE | 5 |
| US-02 | Conducteur | voir tous les codes DTC actifs traduits en langage simple | comprendre ce qui ne va pas sans connaître le jargon automobile | CRITIQUE | 5 |
| US-03 | Conducteur | effacer les codes DTC après une réparation | remettre à zéro le système et vérifier si la panne revient | CRITIQUE | 3 |
| US-04 | Conducteur | voir le niveau de gravité de chaque panne (vert/orange/rouge) | savoir si je peux continuer à rouler ou si je dois arrêter immédiatement | CRITIQUE | 3 |
| US-05 | Mécanicien | accéder aux données brutes des capteurs (mode avancé) | réaliser un diagnostic précis comme avec un outil professionnel | HAUTE | 8 |
| US-06 | Conducteur | être alerté automatiquement quand un nouveau code DTC apparaît | être prévenu d'une panne dès qu'elle se produit, sans surveiller l'app | HAUTE | 5 |

**Critères d'acceptation — US-01**

- La connexion BT s'établit en **< 30 secondes** après activation du contact
- L'app détecte automatiquement le protocole OBD-II (CAN, ISO, KWP…)
- Un message d'erreur clair s'affiche si le boîtier est incompatible
- La connexion se rétablit automatiquement si elle est interrompue

**Critères d'acceptation — US-02**

- Chaque code DTC est traduit : code technique + titre clair + explication simple
- Les causes probables sont listées par ordre de probabilité (1ère cause = la plus fréquente)
- Une recommandation d'action est affichée (réparer soi-même / aller au garage)
- Support minimum : **5 000 codes DTC** couvrant Toyota, Peugeot, Renault, VW, Honda

---

### EPIC 2 — Tableau de bord temps réel (29 pts)

| ID | En tant que… | Je veux… | Afin de… | Priorité | Pts |
|----|--------------|----------|----------|----------|-----|
| US-07 | Conducteur | voir un tableau de bord avec les paramètres clés en temps réel | surveiller la santé pendant que je roule | CRITIQUE | 8 |
| US-08 | Conducteur | recevoir une alerte sonore et visuelle si la température moteur dépasse le seuil critique | éviter une casse moteur par surchauffe | CRITIQUE | 5 |
| US-09 | Conducteur | voir l'état batterie et alternateur en temps réel | anticiper une panne électrique | HAUTE | 3 |
| US-10 | Conducteur | personnaliser les jauges affichées | n'afficher que les paramètres qui m'intéressent | MOYENNE | 5 |
| US-11 | Mécanicien | enregistrer une session de roulage pour analyse ultérieure | diagnostiquer des pannes intermittentes | MOYENNE | 8 |

**Critères d'acceptation — US-07**

- Rafraîchissement minimum : **1 donnée/seconde** par paramètre
- Jauges par défaut : RPM, vitesse, temp. refroidissement, tension batterie, charge moteur
- Chaque jauge : valeur numérique **et** barre de progression colorée
- L'app reste fonctionnelle en arrière-plan (notifications actives)

**Critères d'acceptation — US-08**

- Alerte si temp. **> 100 °C** (attention) ou **> 108 °C** (critique)
- Alerte **sonore** (même si téléphone en silencieux)
- Écran d'alerte **rouge** avec action recommandée
- L'alerte **persiste jusqu'à acquittement** par l'utilisateur

---

### EPIC 3 — Score santé et historique (26 pts)

| ID | En tant que… | Je veux… | Afin de… | Priorité | Pts |
|----|--------------|----------|----------|----------|-----|
| US-12 | Conducteur | voir un score de santé global (0 à 100) | vue synthétique sans lire tous les détails | HAUTE | 5 |
| US-13 | Conducteur | consulter l'historique de toutes les pannes | mémoire mécanique pour anticiper les récidives | HAUTE | 3 |
| US-14 | Conducteur | exporter un rapport PDF complet | communiquer au mécanicien sans retaper | HAUTE | 5 |
| US-15 | Conducteur | recevoir des rappels d'entretien selon le kilométrage | ne jamais rater une maintenance préventive | HAUTE | 5 |
| US-16 | Conducteur | comparer mon véhicule à la moyenne du même modèle | savoir si je suis au-dessus ou en dessous de la norme | MOYENNE | 8 |

**Critères d'acceptation — US-14**

- PDF : date, véhicule, codes DTC, valeurs capteurs, score santé, recommandations
- Génération **< 5 secondes**, partage WhatsApp, email, etc.
- Format **A4**, lisible par un mécanicien sans l'app

---

### EPIC 4 — Module mécanicien et flotte (39 pts)

| ID | En tant que… | Je veux… | Afin de… | Priorité | Pts |
|----|--------------|----------|----------|----------|-----|
| US-17 | Mécanicien | créer un compte professionnel avec outils avancés | utiliser AutoDiag comme outil pro à faible coût | HAUTE | 5 |
| US-18 | Mécanicien | enregistrer le diagnostic d'un client dans son dossier | historique organisé par véhicule réparé | HAUTE | 5 |
| US-19 | Gestionnaire de flotte | voir l'état de tous mes véhicules sur un tableau de bord | identifier immédiatement les véhicules à intervenir | HAUTE | 13 |
| US-20 | Gestionnaire de flotte | recevoir des alertes automatiques sur pannes flotte | intervenir avant immobilisation en route | HAUTE | 8 |
| US-21 | Gestionnaire de flotte | générer un rapport mensuel de l'état de la flotte | planifier et budgétiser les maintenances | MOYENNE | 8 |

**Critères d'acceptation — US-19**

- Tableau de bord : nom véhicule, score santé, dernière connexion, alertes actives
- Filtres : score (< 60 = critique), type d'alerte, conducteur
- Mise à jour **temps réel** à chaque connexion véhicule
- Support jusqu'à **500 véhicules** par compte flotte

---

### EPIC 5 — IA et maintenance prédictive (42 pts)

| ID | En tant que… | Je veux… | Afin de… | Priorité | Pts |
|----|--------------|----------|----------|----------|-----|
| US-22 | Conducteur | recevoir une alerte de panne probable 2 à 4 semaines à l'avance | planifier la réparation et éviter l'immobilisation d'urgence | HAUTE | 13 |
| US-23 | Conducteur | voir la probabilité et la nature d'une panne future | comprendre pourquoi une panne est anticipée | HAUTE | 8 |
| US-24 | Mécanicien | consulter les pannes fréquentes par modèle dans ma région | préparer les pièces à l'avance | MOYENNE | 8 |
| US-25 | Conducteur | que l'app apprenne les habitudes de mon véhicule | alertes personnalisées, pas des seuils génériques | BASSE | 13 |

**Critères d'acceptation — US-22**

- Modèle entraîné sur séries temporelles capteurs **30+ jours**
- Alerte prédictive : composant, probabilité (%), délai estimé
- Disclaimer : *« Prédiction basée sur les données — consultez un mécanicien »*
- Amélioration continue via **feedback loop** mécanicien

---

### Récapitulatif backlog

| Epic | Description | Stories | Complexité | Priorité |
|------|-------------|---------|------------|----------|
| EPIC 1 | Connexion et lecture OBD-II | 6 | 29 pts | CRITIQUE |
| EPIC 2 | Tableau de bord temps réel | 5 | 29 pts | CRITIQUE / HAUTE |
| EPIC 3 | Score santé et historique | 5 | 26 pts | HAUTE / MOYENNE |
| EPIC 4 | Module mécanicien et flotte | 5 | 39 pts | HAUTE / MOYENNE |
| EPIC 5 | IA et maintenance prédictive | 4 | 42 pts | HAUTE / BASSE |
| **TOTAL** | | **25 user stories** | **165 pts** | — |

---

*Document généré à partir de la spécification AutoDiag v1.0 — Juin 2026.*
