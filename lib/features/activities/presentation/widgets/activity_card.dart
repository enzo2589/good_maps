import 'package:flutter/material.dart';
import '../../domain/activity.dart';
import '../../data/activity_service.dart';

class ActivityCard extends StatelessWidget {
  final Activity activity;
  final double? distanceKm;
  final VoidCallback? onTap;
  final VoidCallback? onShowOnMap;
  final VoidCallback? onFavoriteChanged;

  const ActivityCard({
    super.key,
    required this.activity,
    this.distanceKm,
    this.onTap,
    this.onShowOnMap,
    this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activityService = ActivityService();
    final isFavorite = activityService.isFavorite(activity.id);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: Category pill + Rating + Favorite
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: activity.categoryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: activity.categoryColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          activity.categoryIcon,
                          size: 14,
                          color: activity.categoryColor,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          activity.category,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: activity.categoryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Rating
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, size: 18, color: Colors.amber),
                      const SizedBox(width: 2),
                      Text(
                        activity.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        ' (${activity.reviewsCount})',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    iconSize: 22,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFavorite ? Colors.redAccent : Colors.grey.shade500,
                    ),
                    onPressed: () {
                      activityService.toggleFavorite(activity.id);
                      if (onFavoriteChanged != null) {
                        onFavoriteChanged!();
                      }
                    },
                    tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Title
              Text(
                activity.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),

              // Address & distance
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 15, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      activity.address,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (distanceKm != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${distanceKm!.toStringAsFixed(1)} km',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),

              // Description preview
              Text(
                activity.description,
                style: TextStyle(
                  fontSize: 13.5,
                  color: Colors.grey.shade800,
                  height: 1.35,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Accessibility Badges
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final tag in activity.accessibilityTags.take(3))
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_rounded, size: 12, color: Colors.green.shade700),
                          const SizedBox(width: 4),
                          Text(
                            tag,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.green.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (activity.accessibilityTags.length > 3)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '+${activity.accessibilityTags.length - 3}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Action buttons footer
              Row(
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      textStyle: const TextStyle(fontSize: 12.5),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: onTap,
                    icon: const Icon(Icons.info_outline, size: 16),
                    label: const Text('Détails'),
                  ),
                  const SizedBox(width: 8),
                  if (onShowOnMap != null)
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        textStyle: const TextStyle(fontSize: 12.5),
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: onShowOnMap,
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: const Text('Voir sur la carte'),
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
