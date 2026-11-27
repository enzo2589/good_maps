import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/activity.dart';
import 'mock_activities.dart';

class RecommendationResult {
  final Activity activity;
  final double score; // 0.0 à 1.0
  final List<String> matchingReasons;

  const RecommendationResult({
    required this.activity,
    required this.score,
    required this.matchingReasons,
  });

  int get scorePercentage => (score * 100).round();
}

class ActivityService {
  static final ActivityService _instance = ActivityService._internal();
  factory ActivityService() => _instance;
  ActivityService._internal();

  static const _favoritesKey = 'good_maps_favorites';
  static const _lastPlaceKey = 'good_maps_last_place';
  static const _lastAccessibilityKey = 'good_maps_last_accessibility';
  static const _lastInterestsKey = 'good_maps_last_interests';
  static const _lastRadiusKey = 'good_maps_last_radius';

  final Set<String> _favoriteIds = {'1', '2'};
  bool _isInitialized = false;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedFavorites = prefs.getStringList(_favoritesKey);
      if (savedFavorites != null) {
        _favoriteIds.clear();
        _favoriteIds.addAll(savedFavorites);
      }
    } catch (_) {
      // Fallback gracieux si SharedPreferences non disponible
    } finally {
      _isInitialized = true;
    }
  }

  bool isFavorite(String activityId) => _favoriteIds.contains(activityId);

  Future<void> toggleFavorite(String activityId) async {
    if (_favoriteIds.contains(activityId)) {
      _favoriteIds.remove(activityId);
    } else {
      _favoriteIds.add(activityId);
    }
    await _persistFavorites();
  }

  Future<void> _persistFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
    } catch (_) {}
  }

  // --- Mémorisation des préférences de recherche ---
  Future<void> saveSearchPreferences({
    required String place,
    required Set<String> accessibilityNeeds,
    required Set<String> interests,
    required int radiusKm,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastPlaceKey, place);
      await prefs.setStringList(
        _lastAccessibilityKey,
        accessibilityNeeds.toList(),
      );
      await prefs.setStringList(_lastInterestsKey, interests.toList());
      await prefs.setInt(_lastRadiusKey, radiusKm);
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> loadSearchPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final place = prefs.getString(_lastPlaceKey);
      if (place == null) return null;

      final accessibility =
          prefs.getStringList(_lastAccessibilityKey)?.toSet() ?? {};
      final interests = prefs.getStringList(_lastInterestsKey)?.toSet() ?? {};
      final radius = prefs.getInt(_lastRadiusKey) ?? 10;

      return {
        'place': place,
        'accessibility': accessibility,
        'interests': interests,
        'radius': radius,
      };
    } catch (_) {
      return null;
    }
  }

  List<Activity> getFavorites() {
    return mockActivities.where((a) => _favoriteIds.contains(a.id)).toList();
  }

  // --- Algorithme de Recommandations Intelligentes ---
  List<RecommendationResult> getRecommendations({
    Set<String>? userAccessibilityNeeds,
    Set<String>? userInterests,
  }) {
    final needs = userAccessibilityNeeds ?? {'Mobilité réduite'};
    final interests = userInterests ?? {'Culture', 'Nature'};

    final results = <RecommendationResult>[];

    for (final activity in mockActivities) {
      double score = 0.0;
      final reasons = <String>[];

      // Score d'accessibilité (Pondération 60%)
      if (needs.isNotEmpty) {
        int matchingNeeds = 0;
        for (final need in needs) {
          if (activity.accessibilityTags.contains(need)) {
            matchingNeeds++;
            reasons.add('Adapté : $need');
          }
        }
        final accessibilityScore = matchingNeeds / needs.length;
        score += accessibilityScore * 0.6;
      } else {
        score += 0.4;
      }

      // Score d'intérêt (Pondération 25%)
      if (interests.isNotEmpty) {
        int matchingInterests = 0;
        for (final interest in interests) {
          if (activity.interests.contains(interest) ||
              activity.category.toLowerCase() == interest.toLowerCase()) {
            matchingInterests++;
            reasons.add('Thématique : $interest');
          }
        }
        final interestScore = math.min(1.0, matchingInterests / 1.5);
        score += interestScore * 0.25;
      } else {
        score += 0.2;
      }

      // Score de qualité / note (Pondération 15%)
      score += (activity.rating / 5.0) * 0.15;

      // Bonus si dans les favoris
      if (_favoriteIds.contains(activity.id)) {
        reasons.add('Présent dans vos favoris');
      }

      final normalizedScore = score.clamp(0.1, 1.0);
      results.add(
        RecommendationResult(
          activity: activity,
          score: normalizedScore,
          matchingReasons: reasons,
        ),
      );
    }

    // Trier du meilleur score au moins bon
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  List<Activity> search({
    String? query,
    Set<String>? accessibilityNeeds,
    Set<String>? interests,
    double? userLat,
    double? userLng,
    int? maxRadiusKm,
  }) {
    return mockActivities.where((activity) {
      // Filtre par requête textuelle
      if (query != null && query.trim().isNotEmpty) {
        final q = query.toLowerCase().trim();
        final matchName = activity.name.toLowerCase().contains(q);
        final matchDesc = activity.description.toLowerCase().contains(q);
        final matchCategory = activity.category.toLowerCase().contains(q);
        final matchAddress = activity.address.toLowerCase().contains(q);
        if (!matchName && !matchDesc && !matchCategory && !matchAddress) {
          return false;
        }
      }

      // Filtre par besoins d'accessibilité
      if (accessibilityNeeds != null && accessibilityNeeds.isNotEmpty) {
        final matchesAnyAccessibility = accessibilityNeeds.any(
          (need) => activity.accessibilityTags.contains(need),
        );
        if (!matchesAnyAccessibility) {
          return false;
        }
      }

      // Filtre par centres d'intérêt
      if (interests != null && interests.isNotEmpty) {
        final matchesAnyInterest = interests.any(
          (interest) =>
              activity.interests.contains(interest) ||
              activity.category.toLowerCase() == interest.toLowerCase(),
        );
        if (!matchesAnyInterest) {
          return false;
        }
      }

      // Filtre par rayon si coordonnées disponibles
      if (userLat != null && userLng != null && maxRadiusKm != null) {
        final dist = calculateDistanceKm(
          userLat,
          userLng,
          activity.latitude,
          activity.longitude,
        );
        if (dist > maxRadiusKm) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  static double calculateDistanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final rLat1 = _degreesToRadians(lat1);
    final rLat2 = _degreesToRadians(lat2);

    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.sin(dLon / 2) *
            math.sin(dLon / 2) *
            math.cos(rLat1) *
            math.cos(rLat2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * math.pi / 180;
  }
}
