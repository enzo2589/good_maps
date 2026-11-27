import 'package:flutter/material.dart';
import '../../activities/data/activity_service.dart';
import '../../activities/domain/activity.dart';
import '../../activities/presentation/widgets/activity_detail_sheet.dart';

class RecommendationsPage extends StatefulWidget {
  final void Function(Activity activity)? onSelectActivity;

  const RecommendationsPage({super.key, this.onSelectActivity});

  @override
  State<RecommendationsPage> createState() => _RecommendationsPageState();
}

class _RecommendationsPageState extends State<RecommendationsPage> {
  final ActivityService _activityService = ActivityService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recommendations = _activityService.getRecommendations();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommandations IA'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AI Banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary.withValues(alpha: 0.12),
                    theme.colorScheme.secondary.withValues(alpha: 0.08),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Suggestions Personnalisées',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Calculées selon vos besoins d’accessibilité, vos centres d’intérêt et la qualité des retours d’expérience.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade700,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'Les plus adaptées pour vous',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            for (final rec in recommendations)
              _RecommendationCard(
                recommendation: rec,
                onTap: () {
                  ActivityDetailSheet.show(
                    context,
                    rec.activity,
                    onShowOnMap: () {
                      if (widget.onSelectActivity != null) {
                        widget.onSelectActivity!(rec.activity);
                      }
                    },
                  );
                },
                onShowOnMap: () {
                  if (widget.onSelectActivity != null) {
                    widget.onSelectActivity!(rec.activity);
                  }
                },
                onFavoriteToggle: () {
                  setState(() {
                    _activityService.toggleFavorite(rec.activity.id);
                  });
                },
                isFavorite: _activityService.isFavorite(rec.activity.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final RecommendationResult recommendation;
  final VoidCallback onTap;
  final VoidCallback onShowOnMap;
  final VoidCallback onFavoriteToggle;
  final bool isFavorite;

  const _RecommendationCard({
    required this.recommendation,
    required this.onTap,
    required this.onShowOnMap,
    required this.onFavoriteToggle,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final activity = recommendation.activity;
    final percentage = recommendation.scorePercentage;

    final badgeColor = percentage >= 85
        ? const Color(0xFF16A34A)
        : percentage >= 70
            ? const Color(0xFF0284C7)
            : const Color(0xFFD97706);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header : Score pill + Favorite
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_rounded, size: 14, color: badgeColor),
                        const SizedBox(width: 5),
                        Text(
                          '$percentage% de compatibilité',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: badgeColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    iconSize: 22,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFavorite ? Colors.redAccent : Colors.grey.shade500,
                    ),
                    onPressed: onFavoriteToggle,
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Title
              Text(
                activity.name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                activity.address,
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 10),

              // Matching reasons
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final reason in recommendation.matchingReasons.take(3))
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_rounded, size: 13, color: Colors.green.shade700),
                          const SizedBox(width: 4),
                          Text(
                            reason,
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade800),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Action buttons
              Row(
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    onPressed: onTap,
                    icon: const Icon(Icons.info_outline, size: 15),
                    label: const Text('Consulter la fiche'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    onPressed: onShowOnMap,
                    icon: const Icon(Icons.map_rounded, size: 15),
                    label: const Text('Situer sur la carte'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
