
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
      body: Stack(
        children: [
          //Map component
          MapLibreMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(43.653226, -79.383184),
              zoom: 15,
            ),

            styleString: 'https://tiles.openfreemap.org/styles/liberty',
            //TEST LOG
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

          // Search Bar component
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  height: 55,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search restaurants...',
                              border: InputBorder.none,
                            ),
                          ),
                      ),
                      const Icon(
                        Icons.tune,
                        color: Colors.black87,
                      ),
                    ],
                  ),
                ),
              ],
              )
            )
            )
        ]
      )


      // Where to put the navigation bar
      // bottomNavigationBar: ,
    );
  }
}
