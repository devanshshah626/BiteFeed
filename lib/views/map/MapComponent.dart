import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';

import '../../controllers/RestaurantController.dart';

class MapComponent extends StatefulWidget {
  const MapComponent({super.key});

  @override
  State<MapComponent> createState() => _MapComponentState();
}

class _MapComponentState extends State<MapComponent> {
  // Store restaurant coordinates
  List<Geographic> _locations = [];

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    try {
      print("Fetching restaurants...");

      final rawLocations = await RestaurantController.fetchRestaurants();

      print("Restaurants received: ${rawLocations.length}");

      // Convert RestaurantModel into Geographic coordinates
      final loadedLocations = rawLocations
          .map((restaurant) {
            final latitude = restaurant.latitude.toDouble();
            final longitude = restaurant.longitude.toDouble();

            return Geographic(lon: longitude, lat: latitude);
          })
          .where((location) {
            // Validate coordinates
            return location.lat >= -90 &&
                location.lat <= 90 &&
                location.lon >= -180 &&
                location.lon <= 180;
          })
          .toList();

      if (!mounted) return;

      setState(() {
        _locations = loadedLocations;
        _isLoading = false;
      });

      print("Locations loaded: ${_locations.length}");
    } catch (e) {
      print("Error loading restaurants: $e");

      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          MapLibreMap(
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
          "source": "osm"
        }
      ]
    }
    ''',
              initZoom: 12,
              initBearing: 0,
              initPitch: 0,
              initCenter: const Geographic(lon: -78.9429, lat: 43.8975),
            ),

            // Display restaurant markers
            children: [
              WidgetLayer(
                markers: _locations.map((location) {
                  return Marker(
                    point: location,
                    size: const Size.square(40),
                    alignment: Alignment.bottomCenter,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 40,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // Loading indicator
          if (_isLoading) const Center(child: CircularProgressIndicator()),

          // Error message
          if (_error != null)
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Text("Failed to load restaurants: $_error"),
              ),
            ),

          // Restaurant count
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
                child: Text("Restaurants: ${_locations.length}"),
              ),
            ),
        ],
      ),
    );
  }
}
