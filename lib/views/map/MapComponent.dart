
import 'package:bite_feed/models/restaurant_model.dart';
import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';

import '../../controllers/restaurant_controller.dart';
import '../../models/post_model.dart';
import '../../services/restaurant_service.dart';

class MapComponent extends StatefulWidget {
  final RestaurantModel? selectedRestaurant;

  final ValueChanged<List<RestaurantModel>>? onRestaurantsLoaded;

  const MapComponent({
    super.key,
    this.selectedRestaurant,
    this.onRestaurantsLoaded,
  });

  @override
  State<MapComponent> createState() => _MapComponentState();
}

class _MapComponentState extends State<MapComponent> {
  MapController? _controller;
  StyleController? _style;

  List<RestaurantModel> _locations = [];

  bool _isLoading = true;
  String? _error;
  bool _markerImageLoaded = false;

  final Set<String> _registeredMarkerAssets = {};
  @override
  void didUpdateWidget(covariant MapComponent oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selectedRestaurant != null &&
        widget.selectedRestaurant != oldWidget.selectedRestaurant) {
      _zoomToRestaurant(widget.selectedRestaurant!);
    }
  }
  Future<void> _zoomToRestaurant(
      RestaurantModel restaurant) async {
    if (_controller == null) return;

    await _controller!.animateCamera(
      center: restaurant.geographic,
      zoom: 16,
    );
  }
  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  // Fetch restaurants from API
  Future<void> _loadLocations() async {
    try {
      final loadedLocations =
      await RestaurantController.fetchRestaurants();

      if (!mounted) return;

      setState(() {
        _locations = loadedLocations;
        _isLoading = false;
      });
      widget.onRestaurantsLoaded?.call(loadedLocations);

      // Register images if map style has already loaded
      if (_style != null) {
        await _loadMarkerImages(_style!);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = '$e';
        _isLoading = false;
      });
    }
  }

  // Convert asset path into a MapLibre image ID
  String _imageIdForAsset(String assetPath) {
    final fileName = assetPath.split('/').last;
    final imageName = fileName.replaceAll('.png', '');

    return 'cuisine-$imageName';
  }

  // Register all required cuisine images with MapLibre
  Future<void> _loadMarkerImages(StyleController style) async {
    try {
      final assets = _locations
          .map((restaurant) => categorizedImage(restaurant.cuisine))
          .toSet();

      for (final assetPath in assets) {
        if (_registeredMarkerAssets.contains(assetPath)) {
          continue;
        }

        await style.addImageFromAssets(
          id: _imageIdForAsset(assetPath),
          asset: assetPath,
        );

        _registeredMarkerAssets.add(assetPath);
      }

      if (!mounted) return;

      setState(() {
        _markerImageLoaded = true;
      });
    } catch (e) {
      debugPrint('Failed to load marker images: $e');
    }
  }

  // Group restaurants by their cuisine image
  List<MarkerLayer> _buildMarkerLayers() {
    final groupedPoints = <String, List<Feature<Point>>>{};

    for (int i = 0; i < _locations.length; i++) {
      final restaurant = _locations[i];

      final assetPath = categorizedImage(restaurant.cuisine);

      groupedPoints.putIfAbsent(
        assetPath,
            () => [],
      );

      groupedPoints[assetPath]!.add(
        Feature(
          id: 'restaurant-$i',
          geometry: Point(restaurant.geographic),
          properties: {
            'index': i,
            'name': restaurant.name,
          },
        ),
      );
    }

    return groupedPoints.entries.map((entry) {
      return MarkerLayer(
        points: entry.value,
        iconImage: _imageIdForAsset(entry.key),
        iconSize: 0.15,
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
        iconAnchor: IconAnchor.bottom,
      );
    }).toList();
  }

  // Show restaurant details

  void _showRestaurantDetails(RestaurantModel restaurant) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context ).size.height * 0.75,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.background,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              // Restaurant information and posts
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Restaurant image
                      Center(
                        child: Container(
                          width: 110,
                          height: 110,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Image.asset(
                            categorizedImage(restaurant.cuisine),
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Restaurant name
                      Center(
                        child: Text(
                          restaurant.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            restaurant.cuisine,
                            style: TextStyle(
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Restaurant details
                      const Text(
                        'Restaurant Information',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      _restaurantInfoRow(
                        Icons.location_on_outlined,
                        'Address',
                        restaurant.address,
                      ),

                      const SizedBox(height: 12),

                      _restaurantInfoRow(
                        Icons.location_city_outlined,
                        'City',
                        restaurant.city,
                      ),

                      const SizedBox(height: 24),

                      // Posts heading
                      Row(
                        children: [
                          const Text(
                            'Community Posts',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.forum_outlined,
                            color: Colors.green.shade700,
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Load posts from Firebase
                      FutureBuilder<List<PostModel>>(
                        future: RestaurantService().getPostsByRestaurant(
                          restaurant.id,
                          restaurantName: restaurant.name,
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Padding(
                              padding: EdgeInsets.all(30),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          if (snapshot.hasError) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: Text(
                                  'Unable to load restaurant posts.',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            );
                          }

                          final posts = snapshot.data ?? [];

                          if (posts.isEmpty) {
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.rate_review_outlined,
                                    size: 36,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'No posts yet',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Be the first to share your experience!',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 13,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            );
                          }

                          return Column(
                            children: posts.map((post) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    // User and rating
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 17,
                                          backgroundColor:
                                          Colors.green.shade100,
                                          child: Icon(
                                            Icons.person,
                                            color: Colors.green.shade800,
                                            size: 19,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            post.userName,
                                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                              color: Theme.of(context).colorScheme.onSurface,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.star,
                                          color: Colors.amber,
                                          size: 18,
                                        ),
                                        Text(
                                          '${post.rating}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    // Post content
                                    Text(
                                      post.postBody,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurface,
                                        fontSize: 14,
                                        height: 1.5,
                                      ),
                                    ),

                                    // Post image
                                    if (post.imageUrl != null &&
                                        post.imageUrl!.isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      ClipRRect(
                                        borderRadius:
                                        BorderRadius.circular(12),
                                        child: Image.network(
                                          post.imageUrl!,
                                          width: double.infinity,
                                          height: 180,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return const SizedBox.shrink();
                                          },
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),

                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

// Restaurant information row
  Widget _restaurantInfoRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Colors.green.shade700,
          size: 21,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Return the correct image path for each cuisine
  String categorizedImage(String cuisine) {
    const path = 'assets/images/map_markers/';

    final value = cuisine
        .toLowerCase()
        .trim()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');

    const cuisineMap = {
      'burger': 'burger.png',
      'hamburger': 'burger.png',
      'pizza': 'pizza.png',
      'sushi': 'sushi.png',
      'japanese': 'sushi.png',
      'indian': 'curry.png',
      'curry': 'curry.png',
      'italian': 'italian.png',
      'pasta': 'italian.png',
      'chinese': 'dumplings.png',
      'dumpling': 'dumplings.png',
      'seafood': 'seafood.png',
      'fish': 'seafood.png',
      'chicken': 'chicken.png',
      'steak': 'steak.png',
      'thai': 'thai.png',
      'mexican': 'mexican.png',
      'taco': 'tacos.png',
      'ramen': 'ramen.png',
      'noodle': 'ramen.png',
      'sandwich': 'sandwich.png',
      'salad': 'salad.png',
    };

    for (final entry in cuisineMap.entries) {
      if (value.contains(entry.key)) {
        return '$path${entry.value}';
      }
    }

    return '${path}general.png';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: MapLibreMap(
              options: MapOptions(
                initStyle: '''
{
  "version": 8,
  "sources": {
    "osm": {
      "type": "raster",
      "tiles": [
        "https://tile.openstreetmap.org/{z}/{x}/{y}.png"
      ],
      "tileSize": 256,
      "attribution": "© OpenStreetMap contributors"
    }
  },
  "layers": [
    {
      "id": "osm",
      "type": "raster",
      "source": "osm",
      "minzoom": 0,
      "maxzoom": 19
    }
  ]
}
''',
                initZoom: 12,
                initBearing: 0,
                initPitch: 0,
                minZoom: 5,
                maxZoom: 18,
                initCenter: const Geographic(
                  lon: -78.9429,
                  lat: 43.8975,
                ),
              ),

              onMapCreated: (controller) {
                _controller = controller;

                if (widget.selectedRestaurant != null) {
                  _zoomToRestaurant(widget.selectedRestaurant!);
                }
              },

              onEvent: (event) {
                if (event case MapEventClick()) {
                  final features =
                      _controller?.featuresAtPoint(event.screenPoint) ?? [];

                  for (final feature in features) {
                    final index = feature.properties?['index'];

                    if (index is int &&
                        index >= 0 &&
                        index < _locations.length) {
                      _showRestaurantDetails(_locations[index]);
                      break;
                    }
                  }
                }
              },

              // Display grouped cuisine markers
              layers: [
                if (_locations.isNotEmpty && _markerImageLoaded)
                  ..._buildMarkerLayers(),
              ],

              // Load images whenever the map style loads
              onStyleLoaded: (style) async {
                _style = style;

                // A new style requires registering images again
                _registeredMarkerAssets.clear();

                await _loadMarkerImages(style);
              },
            ),
          ),

          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),

          if (_error != null)
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).colorScheme.errorContainer,
                child: Text('Failed to load restaurants: $_error'),
              ),
            ),

          if (!_isLoading && _error == null)
            Positioned(
              top: 40,
              left: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Restaurants: ${_locations.length}',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
