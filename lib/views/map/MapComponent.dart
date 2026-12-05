import 'package:bite_feed/models/RestaurantModel.dart';
import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';

import '../../controllers/RestaurantController.dart';

class MapComponent extends StatefulWidget {
  const MapComponent({super.key});

  @override
  State<MapComponent> createState() => _MapComponentState();
}

class _MapComponentState extends State<MapComponent> {
  MapController? _controller;
  List<RestaurantModel> _locations = [];

  bool _isLoading = true;
  String? _error;
  bool _markerImageLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    try {
      final loadedLocations = await RestaurantController.fetchRestaurants();
      if (!mounted) return;

      setState(() {
        _locations = loadedLocations;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = '$e';
        _isLoading = false;
      });
    }
  }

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
              Text(
                restaurant.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text('Restaurant'),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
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
                initCenter: const Geographic(lon: -78.9429, lat: 43.8975),
              ),
              onMapCreated: (controller) {
                _controller = controller;
              },
              onEvent: (event) {
                if (event case MapEventClick()) {
                  final features =
                      _controller?.featuresAtPoint(event.screenPoint) ?? [];
                  for (final feature in features) {
                    final index = feature.properties?['index'];
                    if (index is int && index >= 0 && index < _locations.length) {
                      _showRestaurantDetails(_locations[index]);
                      break;
                    }
                  }
                }
              },
              layers: [
                if (_locations.isNotEmpty && _markerImageLoaded)
                  MarkerLayer(
                    points: [
                      for (int i = 0; i < _locations.length; i++)
                        Feature(
                          id: 'restaurant-$i',
                          geometry: Point(_locations[i].geographic),
                          properties: {
                            'index': i,
                            'name': _locations[i].name,
                          },
                        ),
                    ],
                    iconImage: 'restaurant-marker',
                    iconSize: 0.6,
                    iconAllowOverlap: true,
                    iconIgnorePlacement: true,
                    iconAnchor: IconAnchor.bottom,
                  ),
              ],
              onStyleLoaded: (style) async {
                await style.addImageFromIconData(
                  id: 'restaurant-marker',
                  iconData: Icons.location_on,
                  color: Colors.red,
                  size: 64,
                );

                if (!mounted) return;
                setState(() {
                  _markerImageLoaded = true;
                });
              },
            ),
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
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
                child: Text('Restaurants: ${_locations.length}'),
              ),
            ),
        ],
      ),
    );
  }
}
