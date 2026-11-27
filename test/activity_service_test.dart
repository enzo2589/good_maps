import 'package:flutter_test/flutter_test.dart';
import 'package:good_maps/features/activities/data/activity_service.dart';

void main() {
  group('ActivityService', () {
    final service = ActivityService();

    test('recherche par besoin d\'accessibilité', () {
      final results = service.search(accessibilityNeeds: {'Fauteuil roulant'});
      expect(results.isNotEmpty, true);
      for (final activity in results) {
        expect(activity.accessibilityTags.contains('Fauteuil roulant'), true);
      }
    });

    test('recherche par centre d\'intérêt', () {
      final results = service.search(interests: {'Nature'});
      expect(results.isNotEmpty, true);
      for (final activity in results) {
        expect(
          activity.interests.contains('Nature') || activity.category == 'Nature',
          true,
        );
      }
    });

    test('calcul de distance Haversine', () {
      // Distance entre Lille (50.62925, 3.057256) et Roubaix (50.6928, 3.1678) ~ 10-12 km
      final dist = ActivityService.calculateDistanceKm(
        50.62925,
        3.057256,
        50.6928,
        3.1678,
      );
      expect(dist > 5 && dist < 20, true);
    });

    test('gestion des favoris', () {
      const testId = '4';
      final initialFav = service.isFavorite(testId);
      service.toggleFavorite(testId);
      expect(service.isFavorite(testId), !initialFav);
      service.toggleFavorite(testId);
      expect(service.isFavorite(testId), initialFav);
    });
  });
}
