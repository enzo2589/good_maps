import 'package:flutter/material.dart';
import '../../activities/data/activity_service.dart';
import '../../activities/domain/activity.dart';
import '../../activities/presentation/widgets/activity_card.dart';
import '../../activities/presentation/widgets/activity_detail_sheet.dart';

class FavoritesPage extends StatefulWidget {
  final void Function(Activity activity)? onSelectActivity;

  const FavoritesPage({super.key, this.onSelectActivity});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final ActivityService _activityService = ActivityService();

  @override
  Widget build(BuildContext context) {
    final favorites = _activityService.getFavorites();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Favoris'),
      ),
      body: favorites.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Aucun favori pour le moment',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Explorez les activités adaptées et appuyez sur le cœur pour les retrouver ici à tout moment.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final activity = favorites[index];
                return ActivityCard(
                  activity: activity,
                  onTap: () {
                    ActivityDetailSheet.show(
                      context,
                      activity,
                      onShowOnMap: () {
                        if (widget.onSelectActivity != null) {
                          widget.onSelectActivity!(activity);
                        }
                      },
                    );
                  },
                  onShowOnMap: () {
                    if (widget.onSelectActivity != null) {
                      widget.onSelectActivity!(activity);
                    }
                  },
                  onFavoriteChanged: () {
                    setState(() {});
                  },
                );
              },
            ),
    );
  }
}
