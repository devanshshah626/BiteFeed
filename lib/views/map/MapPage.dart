
import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MapLibreMap(
        initialCameraPosition: const CameraPosition(
          target: LatLng(43.653226, -79.383184),
          zoom: 5,
        ),

        styleString:
        'https://demotiles.maplibre.org/style.json',

        // onMapCreated: (controller) {
        //   debugPrint('MAP CREATED');
        // },
        //
        // onStyleLoadedCallback: () {
        //   debugPrint('MAP STYLE LOADED');
        // },
        //
        // onMapClick: (point, coordinates) {
        //   debugPrint('MAP CLICKED: $coordinates');
        // },
      ),
      // floatingActionButton: ,
      // Where to put the navigation bar
      // bottomNavigationBar: ,
    );
  }
}
