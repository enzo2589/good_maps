import 'dart:async';

import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../core/config/map_config.dart';
import '../../../core/services/location_service.dart';
import '../../activities/data/mock_activities.dart';
import '../../activities/domain/activity.dart';
import '../../activities/presentation/widgets/activity_detail_sheet.dart';

class MapPage extends StatefulWidget {
  final Activity? initialSelectedActivity;

  const MapPage({super.key, this.initialSelectedActivity});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final LocationService _locationService = LocationService();

  MapLibreMapController? _mapController;
  bool _styleLoaded = false;
  bool _isLocating = false;
  bool _hasUserLocation = false;
  LatLng? _userLocation;

  Activity? _selectedActivity;
  String _selectedCategory = 'Tous';

  final List<String> _categories = [
    'Tous',
    'Musées',
    'Nature',
    'Animaux',
    'Culture',
    'Spectacles',
    'Gastronomie',
  ];

  @override
  void initState() {
    super.initState();
    _selectedActivity = widget.initialSelectedActivity;
  }

  void _onMapCreated(MapLibreMapController controller) {
    _mapController = controller;
    controller.onCircleTapped.add(_onCircleTapped);
  }

  void _onStyleLoaded() async {
    _styleLoaded = true;
    await _addActivityMarkers();
    if (_selectedActivity != null) {
      _focusOnActivity(_selectedActivity!);
    }
  }

  Future<void> _addActivityMarkers() async {
    final controller = _mapController;
    if (controller == null || !_styleLoaded) {
      return;
    }

    try {
      await controller.clearCircles();

      // Add user location circle if present
      if (_userLocation != null) {
        await controller.addCircle(
          CircleOptions(
            geometry: _userLocation!,
            circleRadius: 8,
            circleColor: '#1565C0',
            circleStrokeWidth: 3,
            circleStrokeColor: '#FFFFFF',
          ),
        );
      }

      final activities = _filteredActivities;
      for (final activity in activities) {
        final colorHex = _colorToHex(activity.categoryColor);
        await controller.addCircle(
          CircleOptions(
            geometry: LatLng(activity.latitude, activity.longitude),
            circleRadius: 9,
            circleColor: colorHex,
            circleStrokeWidth: 2.5,
            circleStrokeColor: '#FFFFFF',
          ),
          <String, dynamic>{'activity_id': activity.id},
        );
      }
    } catch (_) {
      // Ignore if maplibre circles not ready
    }
  }

  String _colorToHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
  }

  void _onCircleTapped(Circle circle) {
    final dynamic rawData = circle.data;
    if (rawData is Map) {
      final id = rawData['activity_id']?.toString();
      if (id != null) {
        final found = mockActivities.firstWhere(
          (a) => a.id == id,
          orElse: () => mockActivities.first,
        );
        setState(() {
          _selectedActivity = found;
        });
        _focusOnActivity(found);
      }
    }
  }

  Future<void> _focusOnActivity(Activity activity) async {
    final controller = _mapController;
    if (controller == null || !_styleLoaded) {
      return;
    }

    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(activity.latitude, activity.longitude),
        15,
      ),
      duration: const Duration(milliseconds: 700),
    );
  }

  List<Activity> get _filteredActivities {
    if (_selectedCategory == 'Tous') {
      return mockActivities;
    }
    return mockActivities
        .where((a) => a.category == _selectedCategory)
        .toList();
  }

  Future<void> _recenterLille() async {
    final controller = _mapController;
    if (controller == null || !_styleLoaded) {
      return;
    }

    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(
        const LatLng(MapConfig.lilleLatitude, MapConfig.lilleLongitude),
        MapConfig.initialZoom,
      ),
      duration: const Duration(milliseconds: 600),
    );
  }

  Future<void> _useCurrentLocation() async {
    if (_isLocating) {
      return;
    }

    setState(() {
      _isLocating = true;
    });

    try {
      final position = await _locationService.getCurrentPosition();
      final userLocation = LatLng(position.latitude, position.longitude);

      _userLocation = userLocation;

      final controller = _mapController;
      if (controller == null || !_styleLoaded) {
        _showMessage('La carte n’est pas encore prête.');
        return;
      }

      await _addActivityMarkers();

      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(userLocation, 15),
        duration: const Duration(milliseconds: 900),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _hasUserLocation = true;
      });

      _showMessage('Position actuelle détectée.');
    } on LocationServiceUnavailableException {
      _showMessage('La localisation est désactivée sur cet appareil.');
    } on LocationPermissionDeniedException {
      _showMessage('L’accès à votre position a été refusé.');
    } on LocationPermissionPermanentlyDeniedException {
      _showMessage('L’accès à votre position est bloqué dans les réglages.');
    } on TimeoutException {
      _showMessage('La localisation prend trop de temps. Réessayez.');
    } catch (_) {
      _showMessage('Impossible de récupérer votre position.');
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final activities = _filteredActivities;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte des Activités'),
        actions: [
          IconButton(
            tooltip: 'Recentrer sur Lille',
            icon: const Icon(Icons.center_focus_strong_rounded),
            onPressed: _recenterLille,
          ),
        ],
      ),
      body: Stack(
        children: [
          // MapLibre Map
          Semantics(
            label: 'Carte des activités',
            child: MapLibreMap(
              styleString: MapConfig.styleUrl,
              initialCameraPosition: CameraPosition(
                target: _selectedActivity != null
                    ? LatLng(
                        _selectedActivity!.latitude,
                        _selectedActivity!.longitude,
                      )
                    : const LatLng(
                        MapConfig.lilleLatitude,
                        MapConfig.lilleLongitude,
                      ),
                zoom: _selectedActivity != null ? 14.5 : MapConfig.initialZoom,
              ),
              onMapCreated: _onMapCreated,
              onStyleLoadedCallback: _onStyleLoaded,
            ),
          ),

          // Top floating filter bar
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat == _selectedCategory;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: Theme.of(context).primaryColor,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12.5,
                    ),
                    backgroundColor: Colors.white,
                    elevation: 2,
                    onSelected: (val) {
                      setState(() {
                        _selectedCategory = cat;
                      });
                      _addActivityMarkers();
                    },
                  );
                },
              ),
            ),
          ),

          // Bottom Activity Cards Carousel
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 125,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: activities.length,
                itemBuilder: (context, index) {
                  final activity = activities[index];
                  final isCurrent = _selectedActivity?.id == activity.id;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedActivity = activity;
                      });
                      _focusOnActivity(activity);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 280,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isCurrent
                              ? Theme.of(context).primaryColor
                              : Colors.grey.shade200,
                          width: isCurrent ? 2 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: activity.categoryColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  activity.category,
                                  style: TextStyle(
                                    color: activity.categoryColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                              Text(
                                '${activity.rating}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            activity.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  activity.accessibilityTags.take(2).join(' • '),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.green.shade800,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              InkWell(
                                onTap: () => ActivityDetailSheet.show(
                                  context,
                                  activity,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Détails',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLocating ? null : _useCurrentLocation,
        icon: _isLocating
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.my_location),
        label: Text(
          _hasUserLocation
              ? 'Recentrer sur ma position'
              : 'Utiliser ma position',
        ),
      ),
    );
  }
}
