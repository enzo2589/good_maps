import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_maps/core/theme/app_theme.dart';
import 'package:good_maps/features/main_navigation/presentation/main_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('MainScreen affiche la barre de navigation et permet de basculer', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MainScreen(),
      ),
    );

    // Initialement sur l'onglet Recherche
    expect(find.text('Trouver une activité adaptée'), findsOneWidget);
    expect(find.text('Recherche'), findsOneWidget);
    expect(find.text('Carte'), findsOneWidget);
    expect(find.text('Recommandations'), findsOneWidget);
    expect(find.text('Favoris'), findsOneWidget);

    // Taper sur l'onglet Recommandations
    await tester.tap(find.text('Recommandations'));
    await tester.pumpAndSettle();

    expect(find.text('Recommandations IA'), findsOneWidget);

    // Taper sur l'onglet Favoris
    await tester.tap(find.text('Favoris'));
    await tester.pumpAndSettle();

    expect(find.text('Mes Favoris'), findsOneWidget);

    // Revenir sur Recherche
    await tester.tap(find.text('Recherche'));
    await tester.pumpAndSettle();

    expect(find.text('Trouver une activité adaptée'), findsOneWidget);
  });
}
