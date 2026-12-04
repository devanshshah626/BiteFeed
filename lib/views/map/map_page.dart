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
  bool _adding = false;
  String _submittedQuery = '';
  bool _area = false;
  int _request = 0;
  String? _status;
  bool get _live => widget.store.cloud && PlacesService.endpoint.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (widget.store.cloud) {
      if (!_live) _center = const LatLng(43.8975, -78.9429);
      _search('');
    } else {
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
    setState(() {
      _loading = true;
      _submittedQuery = query.toLowerCase();
      _status = null;
    });
    try {
      final venues = _live
          ? await PlacesService.search(
              query,
              _center.latitude,
              _center.longitude,
              area: _area,
            )
          : (widget.store.cloud
                    ? await PlacesService.whitbyRestaurants()
                    : Venue.samples)
                .where(
                  (venue) => '${venue.name} ${venue.address}'
                      .toLowerCase()
                      .contains(query.toLowerCase()),
                )
                .toList();
      if (!_live) {
        double distance(Venue venue) => Geolocator.distanceBetween(
          _center.latitude,
          _center.longitude,
          venue.lat,
          venue.lng,
        );
        venues.sort((a, b) => distance(a).compareTo(distance(b)));
      }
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

  Future<void> _addRestaurant() async {
    final point = _center;
    final fields = GlobalKey<FormState>();
    var name = '';
    var address = '';
    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add restaurant at map center'),
        scrollable: true,
        content: Form(
          key: fields,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}',
              ),
              const SizedBox(height: 12),
              TextFormField(
                maxLength: 120,
                decoration: const InputDecoration(labelText: 'Restaurant name'),
                onChanged: (value) => name = value.trim(),
                validator: (_) => name.isEmpty ? 'Enter a name' : null,
              ),
              TextFormField(
                maxLength: 250,
                decoration: const InputDecoration(labelText: 'Street address'),
                onChanged: (value) => address = value.trim(),
                validator: (_) => address.isEmpty ? 'Enter an address' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (fields.currentState!.validate()) Navigator.pop(context, true);
            },
            child: const Text('Add restaurant'),
          ),
        ],
      ),
    );
    if (!mounted || submitted != true) return;
    setState(() => _adding = true);
    try {
      final venue = await widget.store.addRestaurant(
        name,
        address,
        point.latitude,
        point.longitude,
      );
      if (!mounted) return;
      _query.clear();
      setState(() => _submittedQuery = '');
      _open(venue);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not add the restaurant.')),
        );
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) {
      final venues = [
        ..._venues,
        ...widget.store.communityVenues.where(
          (venue) => '${venue.name} ${venue.address}'.toLowerCase().contains(
            _submittedQuery,
          ),
        ),
      ];
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Explore',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          actions: [
            IconButton(
              tooltip: 'Add a restaurant',
              onPressed: widget.store.ready && !_adding ? _addRestaurant : null,
              icon: const Icon(Icons.add_location_alt_outlined),
            ),
          ],
        ),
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
              const Text('Showing the Whitby restaurant directory'),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 680;
                  final map = ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: _live
                        ? google.GoogleMap(
                            initialCameraPosition: google.CameraPosition(
                              target: google.LatLng(
                                _center.latitude,
                                _center.longitude,
                              ),
                              zoom: 13,
                            ),
                            onMapCreated: (controller) =>
                                _googleMap = controller,
                            onCameraMove: (position) => _center = LatLng(
                              position.target.latitude,
                              position.target.longitude,
                            ),
                            markers: venues
                                .map(
                                  (venue) => google.Marker(
                                    markerId: google.MarkerId(venue.id),
                                    position: google.LatLng(
                                      venue.lat,
                                      venue.lng,
                                    ),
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
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.bitefeed.bite_feed',
                              ),
                              MarkerLayer(
                                markers: venues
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
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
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
                  );
                  final results = venues.isEmpty
                      ? Center(
                          child: Text(
                            _loading
                                ? 'Finding restaurants…'
                                : 'No restaurants to show.',
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(4, 5, 4, 74),
                          itemCount: venues.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 7),
                          itemBuilder: (context, index) {
                            final venue = venues[index];
                            final scheme = Theme.of(context).colorScheme;
                            return Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 3,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: scheme.secondaryContainer,
                                  foregroundColor: scheme.onSecondaryContainer,
                                  child: const Icon(
                                    Icons.restaurant_outlined,
                                    size: 18,
                                  ),
                                ),
                                title: Text(
                                  venue.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(venue.address),
                                trailing: const Icon(
                                  Icons.chevron_right,
                                  size: 18,
                                ),
                                onTap: () => _open(venue),
                              ),
                            );
                          },
                        );
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Flex(
                      direction: wide ? Axis.horizontal : Axis.vertical,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: wide ? 2 : 3, child: map),
                        SizedBox(width: wide ? 14 : 0, height: wide ? 0 : 10),
                        Expanded(flex: wide ? 1 : 2, child: results),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}
