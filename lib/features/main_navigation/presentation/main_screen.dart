import 'package:flutter/material.dart';
import '../../activities/domain/activity.dart';
import '../../favorites/presentation/favorites_page.dart';
import '../../map/presentation/map_page.dart';
import '../../recommendations/presentation/recommendations_page.dart';
import '../../search/presentation/search_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  Activity? _targetMapActivity;

  void _navigateToMapWithActivity(Activity? activity) {
    setState(() {
      _targetMapActivity = activity;
      _currentIndex = 1; // Onglet Carte
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: switch (_currentIndex) {
        0 => SearchPage(
            onNavigateToMap: _navigateToMapWithActivity,
          ),
        1 => MapPage(
            key: ValueKey(_targetMapActivity?.id ?? 'default_map'),
            initialSelectedActivity: _targetMapActivity,
          ),
        2 => RecommendationsPage(
            onSelectActivity: _navigateToMapWithActivity,
          ),
        3 => FavoritesPage(
            onSelectActivity: _navigateToMapWithActivity,
          ),
        _ => const SizedBox.shrink(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            selectedIcon: Icon(Icons.search),
            label: 'Recherche',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Carte',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'Recommandations',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favoris',
          ),
        ],
      ),
    );
  }
}
