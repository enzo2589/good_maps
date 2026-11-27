import 'package:flutter/material.dart';

class Activity {
  final String id;
  final String name;
  final String description;
  final String category;
  final String address;
  final double latitude;
  final double longitude;
  final double rating;
  final int reviewsCount;
  final String? imageUrl;
  final List<String> accessibilityFeatures;
  final List<String> accessibilityTags;
  final List<String> interests;
  final String pricing;
  final String openingHours;
  final String? phone;
  final String? website;

  const Activity({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.reviewsCount,
    this.imageUrl,
    required this.accessibilityFeatures,
    required this.accessibilityTags,
    required this.interests,
    required this.pricing,
    required this.openingHours,
    this.phone,
    this.website,
  });

  IconData get categoryIcon {
    switch (category) {
      case 'Musées':
      case 'Culture':
        return Icons.museum_rounded;
      case 'Nature':
      case 'Promenade':
        return Icons.park_rounded;
      case 'Animaux':
        return Icons.pets_rounded;
      case 'Histoire':
      case 'Patrimoine':
        return Icons.account_balance_rounded;
      case 'Sport':
        return Icons.fitness_center_rounded;
      case 'Gastronomie':
        return Icons.restaurant_rounded;
      case 'Spectacles':
        return Icons.theater_comedy_rounded;
      case 'Loisirs':
      default:
        return Icons.attractions_rounded;
    }
  }

  Color get categoryColor {
    switch (category) {
      case 'Musées':
      case 'Culture':
        return const Color(0xFF6366F1);
      case 'Nature':
      case 'Promenade':
        return const Color(0xFF10B981);
      case 'Animaux':
        return const Color(0xFFF59E0B);
      case 'Histoire':
      case 'Patrimoine':
        return const Color(0xFF8B5CF6);
      case 'Sport':
        return const Color(0xFFEF4444);
      case 'Gastronomie':
        return const Color(0xFFF97316);
      case 'Spectacles':
        return const Color(0xFFEC4899);
      case 'Loisirs':
      default:
        return const Color(0xFF0EA5E9);
    }
  }
}
