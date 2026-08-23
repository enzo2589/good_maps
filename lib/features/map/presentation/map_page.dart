import 'dart:async';

import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../core/config/map_config.dart';
import '../../../core/services/location_service.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final LocationService _locationService = LocationService();

  MapLibreMapController? _mapController;

  bool _styleLoaded = false;
  bool _isLocating = false;
  bool _hasUserLocation = false;

  void _onMapCreated(MapLibreMapController controller) {
    _mapController = controller;
  }

  void _onStyleLoaded() {
    _styleLoaded = true;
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

      final controller = _mapController;

      if (controller == null || !_styleLoaded) {
        _showMessage('La carte n’est pas encore prête.');
        return;
      }

      await controller.clearCircles();

      await controller.addCircle(
        CircleOptions(
          geometry: userLocation,
          circleRadius: 8,
          circleColor: '#1565C0',
          circleStrokeWidth: 3,
          circleStrokeColor: '#FFFFFF',
        ),
      );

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
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Good Maps')),
      body: Semantics(
        label: 'Carte des activités',
        child: MapLibreMap(
          styleString: MapConfig.styleUrl,
          initialCameraPosition: const CameraPosition(
            target: LatLng(MapConfig.lilleLatitude, MapConfig.lilleLongitude),
            zoom: MapConfig.initialZoom,
          ),
          onMapCreated: _onMapCreated,
          onStyleLoadedCallback: _onStyleLoaded,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLocating ? null : _useCurrentLocation,
        icon: _isLocating
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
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
