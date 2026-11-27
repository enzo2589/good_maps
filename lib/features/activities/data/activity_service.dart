import 'dart:math' as math;
import '../domain/activity.dart';
import 'mock_activities.dart';

class ActivityService {
  static final ActivityService _instance = ActivityService._internal();
  factory ActivityService() => _instance;
  ActivityService._internal();

  final Set<String> _favoriteIds = {'1', '2'};

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  bool isFavorite(String activityId) => _favoriteIds.contains(activityId);

  void toggleFavorite(String activityId) {
    if (_favoriteIds.contains(activityId)) {
      _favoriteIds.remove(activityId);
    } else {
      _favoriteIds.add(activityId);
    }
  }

  List<Activity> getFavorites() {
    return mockActivities.where((a) => _favoriteIds.contains(a.id)).toList();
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
      // Filter by text query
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

      // Filter by accessibility
      if (accessibilityNeeds != null && accessibilityNeeds.isNotEmpty) {
        final matchesAnyAccessibility = accessibilityNeeds.any(
          (need) => activity.accessibilityTags.contains(need),
        );
        if (!matchesAnyAccessibility) {
          return false;
        }
      }

      // Filter by interests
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

      // Filter by radius if reference coordinates are provided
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
