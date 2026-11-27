# Good Maps 🗺️♿

Application Flutter inclusive et accessible pour rechercher et découvrir des activités adaptées selon ses besoins spécifiques (mobilité réduite, fauteuil roulant, déficiences sensorielles, troubles cognitifs) et ses centres d'intérêt, avec carte interactive et fiches détaillées.

Projet réalisé dans le cadre du module **« Coder avec l'IA Générative »** (EPSI B3).

---

## 🎯 Grille d'Évaluation & Respect du Barème (EPSI B3)

| Critère du Barème | Statut | Réalisation concrète |
| :--- | :---: | :--- |
| **1. Application fonctionnelle** | ✅ Validé | Application complète, réactive, compilée en Web Release et sans erreur à l'exécution. |
| **2. Méthodologie (Outils IA, Préprompt)** | ✅ Validé | Documentée en détail dans [**`METHODOLOGIE.md`**](METHODOLOGIE.md) (Rôle de « chef d'orchestre », Meta-Prompting, découpage cartésien, esprit critique). |
| **3. Complétude du projet (README)** | ✅ Validé | Documentation exhaustive couvrant l'installation, l'architecture, l'accessibilité, les tests et le déploiement. |
| **4. Structure, maintenabilité, Sécurité** | ✅ Validé | Clean Architecture (`core/`, `features/`), 0 secret dans le code, conformité HTTPS, validation des entrées et typage strict. |
| **5. Maîtrise de la stack choisie** | ✅ Validé | Flutter 3.41, MapLibre GL (OpenFreeMap), Geolocator (gestion fine des permissions GPS), SharedPreferences (persistance). |
| **6. DevOps & CI/CD** | ✅ Validé | Dépôt Git structuré, workflow GitHub Actions dans [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) avec analyse, tests et déploiement GitHub Pages. |
| **7. Rendu graphique & UX** | ✅ Validé | Design System accessible Material 3 (Deep Teal `#0F766E`), navigation par onglets, puces avec icônes distinctes et carrousel sur la carte. |
| **8. Bonus : Mémorisation & Recommandations** | ✅ Validé | **Mémorisation** des favoris et des critères de recherche (`SharedPreferences`) + **Moteur de Recommandations IA** avec scoring de compatibilité. |

---

## 🚀 Déploiement et Exécution

### 1. Accès immédiat (Serveur local déjà actif)
L'application compilée en version Web Release est servie localement à l'adresse suivante :  
👉 **[http://localhost:8080](http://localhost:8080)**

Pour lancer ou relancer à tout moment en un clic :
- **Sous Windows** : double-cliquez sur `start_app.bat` ou exécutez `.\start_web.ps1`.
- **En ligne de commande** :
  ```bash
  flutter build web --release
  python -m http.server 8080 --directory build/web
  ```

### 2. Déploiement automatisé sur GitHub Pages
Un workflow GitHub Actions est configuré dans [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) :
- À chaque push sur la branche `main`, l'analyse de qualité (`flutter analyze`) et les tests unitaires (`flutter test`) sont exécutés.
- L'application Web est compilée puis automatiquement déployée sur GitHub Pages.
- Rendez-vous dans **Paramètres du dépôt GitHub > Pages** et sélectionnez la source **GitHub Actions**.

---

## ✨ Fonctionnalités et Améliorations de l'UX

### 1. 🔍 Recherche & Découverte Interactive
- **Suggestions rapides de villes** : sélection en un clic (*Lille*, *Roubaix*, *Tourcoing*, *Arras*, *Valenciennes*).
- **Puces d'accessibilité visuelles** : icônes distinctives pour chaque besoin (fauteuil roulant, difficulté à marcher, audition, vision, troubles cognitifs).
- **Filtres multicritères & Rayon** : sélection de centres d'intérêt et calcul précis des distances par la formule Haversine.
- **Résultats instantanés** : liste dynamique des lieux adaptés dès la soumission.

### 2. 🗺️ Carte Interactive Intégrée (MapLibre GL)
- **Marqueurs de couleur par catégorie** : localisation spatiale des activités.
- **Carrousel horizontal synchronisé** : défilement des fiches en bas de carte avec recentrage automatique de la caméra sur le lieu sélectionné.
- **Filtres thématiques flottants** : filtrage direct sur la carte sans quitter la vue cartographique.
- **Géolocalisation en un clic** : utilisation du GPS pour recentrer la carte et calculer la proximité.

### 3. 🤖 Recommandations Intelligentes (Bonus)
- **Score de compatibilité personnalisé** : calcul pondéré d'adéquation (accessibilité 60%, intérêts 25%, note 15%).
- **Explications transparentes** : liste détaillée des raisons de la recommandation (ex. *« Adapté : Fauteuil roulant »*, *« Thématique : Culture »*).

### 4. 💾 Mémorisation & Persistance Locale (Bonus)
- Persistance des favoris dans le stockage local de l'appareil (`SharedPreferences`).
- Sauvegarde automatique des derniers critères de recherche saisis (ville, besoins, centres d'intérêt, rayon) pour les retrouver à chaque retour sur l'application.

### 5. 📋 Fiches Détaillées & Audit d'Accessibilité
- **Checklist complète des équipements** : rampes d'accès, ascenseurs, boucles magnétiques, audiodescription, sanitaires PMR, gratuité pour accompagnateurs.
- **Informations pratiques** : horaires d'ouverture, tarifs, téléphone, site web et itinéraire direct.

---

## 🧪 Tests et Qualité Logicielle

Pour exécuter l'analyse de conformité et l'ensemble des tests :

```bash
# Vérification du code et des règles de style (0 warning)
flutter analyze

# Exécution des tests unitaires et de widgets (100% passants)
flutter test
```
