import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_maps/features/search/presentation/search_page.dart';

void main() {
  testWidgets('le formulaire de recherche affiche les champs essentiels', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SearchPage()));

    expect(find.text('Trouver une activité adaptée'), findsOneWidget);
    expect(find.text('Lieu'), findsOneWidget);
    expect(find.text('Besoins d’accessibilité'), findsOneWidget);
    expect(find.text('Centres d’intérêt'), findsOneWidget);
    expect(find.text('Rayon de recherche'), findsOneWidget);
    expect(find.text('Utiliser ma position'), findsOneWidget);
    expect(find.text('Rechercher des activités'), findsOneWidget);
  });
}
