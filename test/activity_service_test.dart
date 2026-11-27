import 'package:flutter_test/flutter_test.dart';
import 'package:good_maps/features/activities/data/activity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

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
      final dist = ActivityService.calculateDistanceKm(
        50.62925,
        3.057256,
        50.6928,
        3.1678,
      );
      expect(dist > 5 && dist < 20, true);
    });

    test('gestion des favoris et persistance', () async {
      await service.init();
      const testId = '4';
      final initialFav = service.isFavorite(testId);
      await service.toggleFavorite(testId);
      expect(service.isFavorite(testId), !initialFav);
      await service.toggleFavorite(testId);
      expect(service.isFavorite(testId), initialFav);
    });

    test('recommandations intelligentes calculées avec succès', () {
      final recommendations = service.getRecommendations(
        userAccessibilityNeeds: {'Fauteuil roulant'},
        userInterests: {'Culture'},
      );
      expect(recommendations.isNotEmpty, true);
      expect(recommendations.first.score > 0, true);
      expect(recommendations.first.matchingReasons.isNotEmpty, true);
    });

    test('mémorisation des préférences de recherche', () async {
      await service.saveSearchPreferences(
        place: 'Roubaix',
        accessibilityNeeds: {'Fauteuil roulant'},
        interests: {'Musées'},
        radiusKm: 20,
      );

      final loaded = await service.loadSearchPreferences();
      expect(loaded, isNotNull);
      expect(loaded!['place'], 'Roubaix');
      expect((loaded['accessibility'] as Set).contains('Fauteuil roulant'), true);
      expect(loaded['radius'], 20);
    });
  });
}
