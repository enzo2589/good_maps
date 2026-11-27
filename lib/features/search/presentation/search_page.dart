import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/services/location_service.dart';
import '../../activities/data/activity_service.dart';
import '../../activities/domain/activity.dart';
import '../../activities/presentation/widgets/activity_card.dart';
import '../../activities/presentation/widgets/activity_detail_sheet.dart';
import '../../map/presentation/map_page.dart';

class SearchPage extends StatefulWidget {
  final void Function(Activity? activity)? onNavigateToMap;

  const SearchPage({super.key, this.onNavigateToMap});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _accessibilityOptions = <String>[
    'Mobilité réduite',
    'Fauteuil roulant',
    'Difficulté à marcher',
    'Déficience visuelle',
    'Déficience auditive',
    'Troubles cognitifs',
  ];

  static const _interestOptions = <String>[
    'Nature',
    'Animaux',
    'Histoire',
    'Patrimoine',
    'Culture',
    'Musées',
    'Sport',
    'Gastronomie',
    'Spectacles',
    'Loisirs',
    'Promenade',
  ];

  static const _quickCities = <String>[
    'Lille',
    'Roubaix',
    'Tourcoing',
    'Arras',
    'Valenciennes',
  ];

  static const _radiusOptions = <int>[5, 10, 20, 50];

  final _formKey = GlobalKey<FormState>();
  final _placeController = TextEditingController(text: 'Lille');
  final _customAccessibilityController = TextEditingController();
  final _customInterestsController = TextEditingController();
  final _locationService = LocationService();
  final _activityService = ActivityService();
  final _scrollController = ScrollController();

  final Set<String> _selectedAccessibility = {'Mobilité réduite'};
  final Set<String> _selectedInterests = {'Culture', 'Nature'};

  double? _latitude;
  double? _longitude;
  int _radiusKm = 10;
  bool _isLocating = false;

  List<Activity>? _searchResults;
  bool _hasSearched = false;

  bool get _hasCurrentLocation => _latitude != null && _longitude != null;

  @override
  void initState() {
    super.initState();
    _initPreferences();
  }

  Future<void> _initPreferences() async {
    await _activityService.init();
    final prefs = await _activityService.loadSearchPreferences();
    if (prefs != null && mounted) {
      setState(() {
        _placeController.text = prefs['place'] as String? ?? 'Lille';
        _selectedAccessibility.clear();
        _selectedAccessibility.addAll(
          (prefs['accessibility'] as Set<String>?) ?? {},
        );
        _selectedInterests.clear();
        _selectedInterests.addAll(
          (prefs['interests'] as Set<String>?) ?? {},
        );
        _radiusKm = prefs['radius'] as int? ?? 10;
      });
    }
    _performSearch(notify: false);
  }

  @override
  void dispose() {
    _placeController.dispose();
    _customAccessibilityController.dispose();
    _customInterestsController.dispose();
    _scrollController.dispose();
    super.dispose();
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

      if (!mounted) {
        return;
      }

      _placeController.clear();
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });

      _showMessage('Votre position actuelle sera utilisée pour la recherche.');
      _performSearch();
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

  void _onPlaceChanged(String value) {
    if (value.trim().isEmpty || !_hasCurrentLocation) {
      return;
    }

    setState(() {
      _latitude = null;
      _longitude = null;
    });
  }

  void _resetFilters() {
    setState(() {
      _placeController.text = 'Lille';
      _latitude = null;
      _longitude = null;
      _selectedAccessibility.clear();
      _selectedInterests.clear();
      _customAccessibilityController.clear();
      _customInterestsController.clear();
      _radiusKm = 10;
    });
    _performSearch();
    _showMessage('Filtres réinitialisés.');
  }

  void _performSearch({bool notify = true}) {
    final results = _activityService.search(
      query: _customInterestsController.text.trim().isNotEmpty
          ? _customInterestsController.text.trim()
          : null,
      accessibilityNeeds: _selectedAccessibility.isNotEmpty
          ? _selectedAccessibility
          : null,
      interests: _selectedInterests.isNotEmpty ? _selectedInterests : null,
      userLat: _latitude,
      userLng: _longitude,
      maxRadiusKm: _radiusKm,
    );

    setState(() {
      _searchResults = results;
      _hasSearched = true;
    });

    _activityService.saveSearchPreferences(
      place: _placeController.text,
      accessibilityNeeds: _selectedAccessibility,
      interests: _selectedInterests,
      radiusKm: _radiusKm,
    );

    if (notify) {
      _showMessage(
        '${results.length} activité${results.length > 1 ? 's' : ''} adaptée${results.length > 1 ? 's' : ''} trouvée${results.length > 1 ? 's' : ''}.',
      );
    }
  }

  void _submit() {
    final formIsValid = _formKey.currentState?.validate() ?? false;

    if (!formIsValid) {
      return;
    }

    final hasFreeInterest = _customInterestsController.text.trim().isNotEmpty;
    if (_selectedInterests.isEmpty && !hasFreeInterest) {
      _showMessage('Indiquez au moins un centre d’intérêt.');
      return;
    }

    _performSearch();

    // Scroll slightly down to results
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          700,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openMap([Activity? activity]) {
    if (widget.onNavigateToMap != null) {
      widget.onNavigateToMap!(activity);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MapPage(initialSelectedActivity: activity),
        ),
      );
    }
  }

  IconData _getAccessibilityIcon(String option) {
    switch (option) {
      case 'Fauteuil roulant':
      case 'Mobilité réduite':
        return Icons.accessible_rounded;
      case 'Difficulté à marcher':
        return Icons.nordic_walking_rounded;
      case 'Déficience visuelle':
        return Icons.visibility_rounded;
      case 'Déficience auditive':
        return Icons.hearing_rounded;
      case 'Troubles cognitifs':
        return Icons.psychology_rounded;
      default:
        return Icons.check_circle_outline;
    }
  }

  IconData _getInterestIcon(String option) {
    switch (option) {
      case 'Nature':
        return Icons.park_rounded;
      case 'Animaux':
        return Icons.pets_rounded;
      case 'Histoire':
      case 'Patrimoine':
        return Icons.account_balance_rounded;
      case 'Culture':
      case 'Musées':
        return Icons.museum_rounded;
      case 'Sport':
        return Icons.fitness_center_rounded;
      case 'Gastronomie':
        return Icons.restaurant_rounded;
      case 'Spectacles':
        return Icons.theater_comedy_rounded;
      case 'Loisirs':
      case 'Promenade':
      default:
        return Icons.directions_walk_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = _searchResults ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.map_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Good Maps'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _openMap(),
            tooltip: 'Voir la carte de test',
            icon: const Icon(Icons.map_outlined),
          ),
          IconButton(
            onPressed: _resetFilters,
            tooltip: 'Réinitialiser les filtres',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary.withValues(alpha: 0.08),
                            theme.colorScheme.primary.withValues(alpha: 0.02),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.colorScheme.primary.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trouver une activité adaptée',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Indiquez un lieu, vos besoins d’accessibilité et ce qui vous intéresse.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade700,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Section 1: Lieu
                    _SectionTitle(
                      icon: Icons.location_on_outlined,
                      title: 'Où chercher ?',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _placeController,
                      decoration: InputDecoration(
                        labelText: 'Lieu',
                        hintText: 'Ex. Lille, Arras, Valenciennes…',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _placeController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  setState(() {
                                    _placeController.clear();
                                  });
                                },
                              )
                            : null,
                      ),
                      textInputAction: TextInputAction.next,
                      onChanged: _onPlaceChanged,
                      validator: (value) {
                        if (_hasCurrentLocation) {
                          return null;
                        }

                        if (value == null || value.trim().isEmpty) {
                          return 'Saisissez un lieu ou utilisez votre position.';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 10),

                    // Quick City Suggestion Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Text(
                          'Suggestions rapides :',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        for (final city in _quickCities)
                          ActionChip(
                            label: Text(city),
                            labelStyle: const TextStyle(fontSize: 12),
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              setState(() {
                                _placeController.text = city;
                                _latitude = null;
                                _longitude = null;
                              });
                              _performSearch();
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _isLocating ? null : _useCurrentLocation,
                      icon: _isLocating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              _hasCurrentLocation
                                  ? Icons.my_location
                                  : Icons.location_searching,
                              size: 18,
                            ),
                      label: Text(
                        _hasCurrentLocation
                            ? 'Position actuelle sélectionnée'
                            : 'Utiliser ma position',
                      ),
                    ),
                    if (_hasCurrentLocation) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: Colors.blue.shade700,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'La position est utilisée uniquement pour cette recherche et n’est pas enregistrée.',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),

                    // Section 2: Besoins d'accessibilité
                    _SectionTitle(
                      icon: Icons.accessible_forward_outlined,
                      title: 'Besoins d’accessibilité',
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sélectionnez seulement les besoins qui vous sont utiles.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in _accessibilityOptions)
                          FilterChip(
                            avatar: Icon(
                              _getAccessibilityIcon(option),
                              size: 16,
                              color: _selectedAccessibility.contains(option)
                                  ? Colors.white
                                  : theme.colorScheme.primary,
                            ),
                            label: Text(option),
                            selected: _selectedAccessibility.contains(option),
                            selectedColor: theme.colorScheme.primary,
                            labelStyle: TextStyle(
                              color: _selectedAccessibility.contains(option)
                                  ? Colors.white
                                  : Colors.black87,
                              fontWeight:
                                  _selectedAccessibility.contains(option)
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                              fontSize: 13,
                            ),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedAccessibility.add(option);
                                } else {
                                  _selectedAccessibility.remove(option);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _customAccessibilityController,
                      decoration: const InputDecoration(
                        labelText: 'Autres besoins',
                        hintText:
                            'Vous pouvez préciser librement vos contraintes',
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 28),

                    // Section 3: Centres d'intérêt
                    _SectionTitle(
                      icon: Icons.interests_outlined,
                      title: 'Centres d’intérêt',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in _interestOptions)
                          FilterChip(
                            avatar: Icon(
                              _getInterestIcon(option),
                              size: 16,
                              color: _selectedInterests.contains(option)
                                  ? Colors.white
                                  : Colors.grey.shade700,
                            ),
                            label: Text(option),
                            selected: _selectedInterests.contains(option),
                            selectedColor: theme.colorScheme.primary,
                            labelStyle: TextStyle(
                              color: _selectedInterests.contains(option)
                                  ? Colors.white
                                  : Colors.black87,
                              fontWeight: _selectedInterests.contains(option)
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 13,
                            ),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedInterests.add(option);
                                } else {
                                  _selectedInterests.remove(option);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _customInterestsController,
                      decoration: const InputDecoration(
                        labelText: 'Autres centres d’intérêt',
                        hintText:
                            'Ex. photographie, trains, jardins japonais…',
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 28),

                    // Section 4: Rayon
                    _SectionTitle(
                      icon: Icons.radar_outlined,
                      title: 'Rayon de recherche',
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: _radiusKm,
                      decoration: const InputDecoration(
                        labelText: 'Distance maximale',
                      ),
                      items: [
                        for (final radius in _radiusOptions)
                          DropdownMenuItem<int>(
                            value: radius,
                            child: Text('$radius km autour du lieu'),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }

                        setState(() {
                          _radiusKm = value;
                        });
                      },
                    ),
                    const SizedBox(height: 28),

                    // Search Button
                    FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.search_rounded),
                      label: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          'Rechercher des activités',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Results Section
                    if (_hasSearched) ...[
                      const Divider(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Résultats disponibles',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${results.length} lieu${results.length > 1 ? 'x' : ''} adapté${results.length > 1 ? 's' : ''} à vos critères',
                                  style: TextStyle(
                                    color: Colors.green.shade800,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (results.isNotEmpty)
                            FilledButton.tonalIcon(
                              onPressed: () => _openMap(),
                              icon: const Icon(Icons.map_rounded, size: 18),
                              label: const Text('Tout voir sur la carte'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (results.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Aucune activité ne correspond exactement à tous ces critères',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Essayez d’élargir vos centres d’intérêt ou d’augmenter le rayon de recherche.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 16),
                              OutlinedButton(
                                onPressed: _resetFilters,
                                child: const Text('Réinitialiser les filtres'),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: results.length,
                          itemBuilder: (context, index) {
                            final activity = results[index];
                            final dist = _latitude != null && _longitude != null
                                ? ActivityService.calculateDistanceKm(
                                    _latitude!,
                                    _longitude!,
                                    activity.latitude,
                                    activity.longitude,
                                  )
                                : null;

                            return ActivityCard(
                              activity: activity,
                              distanceKm: dist,
                              onTap: () {
                                ActivityDetailSheet.show(
                                  context,
                                  activity,
                                  onShowOnMap: () => _openMap(activity),
                                );
                              },
                              onShowOnMap: () => _openMap(activity),
                              onFavoriteChanged: () {
                                setState(() {});
                              },
                            );
                          },
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).primaryColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
          ),
        ),
      ],
    );
  }
}
