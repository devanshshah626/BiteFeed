import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/venue.dart';

class MapComponent extends StatelessWidget {
  const MapComponent({
    super.key,
    required this.controller,
    required this.center,
    required this.venues,
    required this.onCenterChanged,
    required this.onVenueTap,
  });

  final MapController controller;
  final LatLng center;
  final List<Venue> venues;
  final ValueChanged<LatLng> onCenterChanged;
  final ValueChanged<Venue> onVenueTap;

  @override
  Widget build(BuildContext context) {
    final markerColor = Theme.of(context).colorScheme.primary;
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 13,
        onPositionChanged: (camera, hasGesture) {
          if (hasGesture) onCenterChanged(camera.center);
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.bitefeed.bite_feed',
        ),
        MarkerLayer(
          markers: [
            for (final venue in venues)
              Marker(
                point: LatLng(venue.lat, venue.lng),
                width: 50,
                height: 50,
                child: IconButton(
                  tooltip: venue.name,
                  onPressed: () => onVenueTap(venue),
                  icon: Icon(Icons.location_on, size: 34, color: markerColor),
                ),
              ),
          ],
        ),
        SimpleAttributionLayer.singleLink(text: '© OpenStreetMap contributors'),
      ],
    );
  }
}
