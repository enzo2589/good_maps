# Méthodologie de Développement avec l'IA Générative 🤖🎼

> **Projet :** Good Maps — Application inclusive de cartographie et de recherche d'activités adaptées  
> **Formation :** EPSI — Coder avec l'IA Générative (B3)  
> **Auteur :** Enzo Deyrich  
> **Formateur :** Thibault Vinchent  

---

## 1. Posture : Le développeur comme « Chef d'orchestre »

Dans la lignée des principes exposés dans le cours, l'approche retenue pour Good Maps n'est pas le « vibe coding » passif ou le « prompt gambling », mais une démarche d'**orchestration rigoureuse** :
- **Compréhension des besoins métiers profonds** : concevoir une application réellement inclusive (personnes à mobilité réduite, malvoyants, malentendants, troubles cognitifs) que l'IA ne peut deviner sans cadrage humain précis.
- **Décomposition cartésienne** : découpage du problème global en sous-problèmes maîtrisables (modélisation du domaine, services avec persistance, composants d'interface Material 3, cartographie OpenFreeMap/MapLibre, moteur de scoring de recommandations, pipeline CI/CD).
- **Contrôle et esprit critique** : vérification systématique du code généré pour éliminer toute hallucination technique (ex. incompatibilités de versions du SDK Dart, typages null-safety, dépréciations d'API Flutter).

---

## 2. Outils IA Mobilisés

| Outil IA | Rôle & Usage | Bénéfice apporté |
| :--- | :--- | :--- |
| **Google Antigravity & Gemini 3.8 Flash** | Conduite de projet de bout en bout, refactorisation, mise en place de la stack, devops et tests | Vitesse d'exécution élevée, analyse multi-fichiers et prise en compte directe du terminal et du système de fichiers |
| **Cursor / VSCode AI** | Édition contextuelle de code, complétion intelligente et navigation rapide | Fluidité dans l'intégration des composants d'interface Flutter |
| **Audit continu & Linter Dart** | Garde-fou automatisé (`flutter analyze`, `flutter test`) | Validation objective et systématique de la qualité logicielle sans biais de complaisance |

---

## 3. Le Préprompt Structurant (Meta-Prompting)

Conformément à la consigne « *faites un prompt préalable qui vous sort le bon prompt à faire* », un préprompt de cadrage stratégique a été défini avant toute génération de code :

```text
[PRÉPROMPT DE CADRAGE - ARCHITECTE SENIOR FLUTTER & INCLUSION]

Tu es un architecte logiciel expert Flutter/Dart et spécialiste de l'accessibilité numérique (RGAA / WCAG).
Tu agis sous la direction d'un développeur chef d'orchestre dans le cadre du projet académique EPSI "Good Maps".

OBJECTIFS DU PROJET :
1. Développer une application de cartographie inclusive (Lille & Hauts-de-France) basée sur MapLibre GL et Flutter.
2. Respecter les critères du barème :
   - Application fonctionnelle et fluide
   - Méthodologie IA transparente et documentée
   - Architecture modulaire et maintenable (Clean Architecture)
   - Prise en compte rigoureuse de la sécurité (pas de secrets dans le repo, requêtes HTTPS)
   - DevOps : CI/CD GitHub Actions vers GitHub Pages
   - Respect de la maquette et amélioration de l'UX
   - Bonus : persistance locale (mémorisation) et moteur de recommandations personnalisées.

RÈGLES D'OR DE GÉNÉRATION :
- Découpe chaque fonctionnalité en tâches unitaires vérifiables.
- Ne fais aucune supposition hasardeuse sur les APIs sans tester.
- Maintiens 100% de compatibilité avec les tests initiaux.
- Justifie chaque choix technique et architectural.
```

---

## 4. Découpage et Cycle de Développement

```mermaid
flowchart LR
    A["1. Audit du Starter & Fix SDK"] --> B["2. Conception Modèle & Données"]
    B --> C["3. Refonte UX Material 3 & Navigation"]
    C --> D["4. Carte Interactive MapLibre"]
    D --> E["5. Bonus : Mémorisation & Recommandations"]
    E --> F["6. Tests & Pipeline DevOps"]
```

### Étape 1 : Diagnostic et fiabilisation de l'environnement
- Identification d'une contrainte bloquante dans `pubspec.yaml` (`sdk: ^3.13.1` incompatible avec le SDK Dart 3.11 de Flutter 3.41).
- Correction contrôlée vers `sdk: '>=3.11.0 <4.0.0'` permettant la résolution propre des dépendances (`geolocator`, `maplibre_gl`, `shared_preferences`).

### Étape 2 : Modélisation métier inclusive
- Création du modèle `Activity` avec gestion fine des handicaps :
  - *Mobilité réduite / Fauteuil roulant*
  - *Difficulté à marcher*
  - *Déficience auditive (boucle magnétique, LSF, sous-titres)*
  - *Déficience visuelle (visites tactiles, audiodescription)*
  - *Troubles cognitifs (parcours calmes, signalétique simplifiée)*
- Base réaliste de lieux emblématiques des Hauts-de-France (Palais des Beaux-Arts, Parc de la Citadelle, La Piscine de Roubaix, Opéra de Lille, Zoo, Halles de Wazemmes, Maison de Gaulle).

### Étape 3 : Refonte UX & Accessibilité
- Système de navigation moderne à 4 onglets (`MainScreen`) :
  - **Recherche** : formulaire avec suggestions rapides de communes (Lille, Roubaix, Tourcoing...), puces avec icônes distinctes et curseur de rayon.
  - **Carte** : affichage spatialisé MapLibre avec repères thématiques colorés et carrousel synchronisé.
  - **Recommandations** : moteur d'affinité avec pourcentage de compatibilité.
  - **Favoris** : espace personnel sauvegardé.
- Application d'un thème Material 3 accessible (`AppTheme`) avec un contraste validé (Teal `#0F766E` et fond ardoise clair).

### Étape 4 : Bonus implémentés
1. **Mémorisation (Persistance)** :
   - Sauvegarde dans `SharedPreferences` des favoris de l'utilisateur.
   - Mémorisation automatique des derniers critères de recherche (lieu, handicaps sélectionnés, centres d'intérêt, rayon en km) pour retrouver son état au rechargement.
2. **Recommandations personnalisées** :
   - Algorithme de scoring multicritère pondéré :
     - 60% adéquation aux besoins d'accessibilité exprimés
     - 25% adéquation aux centres d'intérêt
     - 15% note et avis vérifiés
   - Restitution transparente des raisons du choix (*ex : "Adapté : Fauteuil roulant", "Thématique : Culture"*).

---

## 5. Sécurité, Éthique et Conformité IA Act

- **Transparence et explicabilité** : l'utilisateur comprend pourquoi une activité lui est recommandée grâce au détail des critères.
- **Confidentialité des données de localisation** : les coordonnées GPS ne sont utilisées que localement pour le calcul de distance Haversine immédiat et ne sont jamais téléversées sur un serveur distant.
- **Sécurité logicielle** : absence totale de clés API ou tokens secrets dans le dépôt git public. Toutes les sources cartographiques et scripts tiers transitent exclusivement via HTTPS.
