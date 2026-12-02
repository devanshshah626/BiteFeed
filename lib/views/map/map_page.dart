import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as google;
import 'package:latlong2/latlong.dart';

import '../../models/venue.dart';
import '../../services/places_service.dart';
import '../../services/post_service.dart';
import 'venue_sheet.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key, required this.store});
  final PostService store;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  static const _toronto = LatLng(43.653226, -79.383184);
  final _query = TextEditingController();
  final _map = MapController();
  google.GoogleMapController? _googleMap;
  LatLng _center = _toronto;
  List<Venue> _venues = const [];
  bool _loading = false;
  bool _area = false;
  int _request = 0;
  String? _status;
  bool get _live => widget.store.cloud && PlacesService.endpoint.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_live) {
      _search('');
    } else if (!widget.store.cloud) {
      _venues = Venue.samples;
    }
  }

  @override
  void dispose() {
    _query.dispose();
    _map.dispose();
    // GoogleMap owns the platform controller and disposes it with the widget.
    super.dispose();
  }

  Future<void> _search(String value) async {
    final request = ++_request;
    final query = value.trim();
    if (!_live) {
      final matches = widget.store.cloud
          ? <Venue>[]
          : Venue.samples
                .where(
                  (venue) => '${venue.name} ${venue.address}'
                      .toLowerCase()
                      .contains(query.toLowerCase()),
                )
                .toList();
      if (!widget.store.cloud) {
        matches.sort(
          (a, b) =>
              Geolocator.distanceBetween(
                _center.latitude,
                _center.longitude,
                a.lat,
                a.lng,
              ).compareTo(
                Geolocator.distanceBetween(
                  _center.latitude,
                  _center.longitude,
                  b.lat,
                  b.lng,
                ),
              ),
        );
      }
      setState(() => _venues = matches);
      if (query.isNotEmpty && matches.isNotEmpty) {
        _move(LatLng(matches.first.lat, matches.first.lng));
      }
      return;
    }
    setState(() {
      _loading = true;
      _status = null;
    });
    try {
      final venues = await PlacesService.search(
        query,
        _center.latitude,
        _center.longitude,
        area: _area,
      );
      if (!mounted || request != _request) return;
      setState(() => _venues = venues);
      if (query.isNotEmpty && venues.isNotEmpty) {
        _move(LatLng(venues.first.lat, venues.first.lng));
      }
    } catch (_) {
      if (mounted && request == _request) {
        setState(
          () => _status = 'Restaurant search is unavailable. Try again.',
        );
      }
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  void _move(LatLng point) {
    _center = point;
    if (_live) {
      _googleMap?.animateCamera(
        google.CameraUpdate.newLatLngZoom(
          google.LatLng(point.latitude, point.longitude),
          14,
        ),
      );
    } else {
      _map.move(point, 14);
    }
  }

  Future<void> _nearMe() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('Location permission denied');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (!mounted) return;
      _move(LatLng(position.latitude, position.longitude));
      _query.clear();
      await _search('');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Location unavailable. Check device permissions or search by neighborhood.',
            ),
          ),
        );
      }
    }
  }

  void _open(Venue venue) => showVenue(context, widget.store, venue);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Explore')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _query,
                  onSubmitted: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: 'Restaurant or neighborhood',
                    suffixIcon: IconButton(
                      tooltip: 'Search',
                      onPressed: () => _search(_query.text),
                      icon: const Icon(Icons.search),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Near me',
                onPressed: _nearMe,
                icon: const Icon(Icons.my_location),
              ),
            ],
          ),
        ),
        if (_live)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: FilterChip(
                label: const Text('Search by address or area'),
                selected: _area,
                onSelected: (selected) => setState(() => _area = selected),
              ),
            ),
          ),
        if (_loading) const LinearProgressIndicator(),
        if (_status case final status?) Text(status),
        if (widget.store.cloud && !_live)
          const Text('Live restaurant search has not been configured.'),
        Expanded(
          flex: 3,
          child: _live
              ? google.GoogleMap(
                  initialCameraPosition: google.CameraPosition(
                    target: google.LatLng(_center.latitude, _center.longitude),
                    zoom: 13,
                  ),
                  onMapCreated: (controller) => _googleMap = controller,
                  onCameraMove: (position) => _center = LatLng(
                    position.target.latitude,
                    position.target.longitude,
                  ),
                  markers: _venues
                      .map(
                        (venue) => google.Marker(
                          markerId: google.MarkerId(venue.id),
                          position: google.LatLng(venue.lat, venue.lng),
                          onTap: () => _open(venue),
                        ),
                      )
                      .toSet(),
                )
              : FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: _center,
                    initialZoom: 13,
                    onPositionChanged: (camera, hasGesture) {
                      if (hasGesture) _center = camera.center;
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.bitefeed.bite_feed',
                    ),
                    MarkerLayer(
                      markers: _venues
                          .map(
                            (venue) => Marker(
                              point: LatLng(venue.lat, venue.lng),
                              width: 50,
                              height: 50,
                              child: IconButton(
                                tooltip: venue.name,
                                onPressed: () => _open(venue),
                                icon: Icon(
                                  Icons.location_on,
                                  size: 34,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    SimpleAttributionLayer.singleLink(
                      text: '© OpenStreetMap contributors',
                    ),
                  ],
                ),
        ),
        Expanded(
          flex: 2,
          child: _venues.isEmpty
              ? Center(
                  child: Text(
                    _loading
                        ? 'Finding restaurants…'
                        : 'No restaurants to show.',
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 68),
                  itemCount: _venues.length,
                  itemBuilder: (context, index) {
                    final venue = _venues[index];
                    return ListTile(
                      leading: const Icon(Icons.restaurant_outlined),
                      title: Text(venue.name),
                      subtitle: Text(venue.address),
                      onTap: () => _open(venue),
                    );
                  },
                ),
        ),
      ],
    ),
  );
}
