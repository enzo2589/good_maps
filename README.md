# Good Maps 🗺️♿

Application Flutter inclusive et accessible pour rechercher et découvrir des activités adaptées selon ses besoins spécifiques (mobilité réduite, fauteuil roulant, déficiences sensorielles, troubles cognitifs) et ses centres d'intérêt, avec carte interactive et fiches détaillées.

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
- À chaque push sur la branche `main`, les tests automatiques sont exécutés.
- L'application Web est compilée puis automatiquement déployée sur GitHub Pages.
- Rendez-vous dans **Paramètres du dépôt GitHub > Pages** et sélectionnez la source **GitHub Actions**.

---

## ✨ Améliorations de l'Expérience Utilisateur (UX)

L'application a été enrichie pour offrir une expérience fluide, intuitive et accessible :

### 1. 🔍 Recherche & Découverte Interactive
- **Suggestions rapides de villes** : un clic pour sélectionner Lille, Roubaix, Tourcoing, Arras, etc.
- **Puces d'accessibilité visuelles** : icônes représentatives pour chaque handicap (fauteuil roulant, marche, audition, vision, cognition).
- **Filtres par centre d'intérêt & rayon** : sélection par centres d'intérêt (nature, musées, spectacles...) et calcul précis de la distance via la formule Haversine.
- **Résultats instantanés** : liste interactive mise à jour dès la soumission avec calcul des distances et taux d'adaptation.

### 2. 🗺️ Carte Interactive Intégrée (MapLibre GL)
- **Marqueurs de couleur par catégorie** : visualisation directe de chaque activité adaptée sur la carte.
- **Carrousel horizontal de prévisualisation** : défilement des fiches au bas de la carte, avec zoom automatique sur le lieu sélectionné.
- **Filtres par catégorie en superposition** : boutons flottants pour filtrer directement sur la carte sans quitter la vue cartographique.
- **Géolocalisation en un clic** : bouton pour utiliser sa position actuelle et afficher les activités à proximité.

### 3. 📋 Fiches Détaillées & Audit d'Accessibilité
- **Checklist complète des équipements** : rampes, ascenseurs, boucles magnétiques, maquettes tactiles, sous-titres, gratuité pour accompagnateurs.
- **Informations pratiques** : horaires, tarifs, contacts (téléphone, site web, itinéraire).
- **Bouton d'action directe** : transition instantanée entre la fiche et le repère sur la carte.

### 4. ❤️ Gestion des Favoris
- Sauvegarde instantanée des lieux préférés dans un onglet dédié.
- État vide soigné avec conseils d'exploration.

### 5. 🎨 Design System Accessible
- Palette de couleurs contrastée et apaisante (Teal profond `#0F766E` et ardoise claire).
- Typographie soignée, retour haptique et notifications de confirmation claires.
- Barre de navigation moderne (Material 3 NavigationBar).

---

## 🧪 Tests et Qualité

Pour lancer l'analyse de conformité et l'ensemble des tests :

```bash
# Vérification du code et des règles de style
flutter analyze

# Exécution des tests unitaires et widgets
flutter test
```

Tous les tests passent avec succès :
- Configuration cartographique sécurisée HTTPS et coordonnées
- Conformité des champs essentiels du formulaire
- Filtres et calculs de distance du service d'activités
- Navigation entre les écrans principaux
