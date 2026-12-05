
import 'package:bite_feed/models/RestaurantModel.dart';
import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';

import '../../controllers/RestaurantController.dart';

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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                categorizedImage(restaurant.cuisine),
                width: 100,
                height: 100,
                fit: BoxFit.contain,
              ),
              Text(
                restaurant.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text('Cuisine: ${restaurant.cuisine}'),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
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
                color: Colors.white,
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
                  color: Colors.white,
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
