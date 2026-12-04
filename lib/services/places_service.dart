import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../models/venue.dart';

class PlacesService {
  static const endpoint = String.fromEnvironment('PLACES_ENDPOINT');
  static const _worker = 'https://backend-worker.an-le-f2f.workers.dev/';
  static Future<List<Venue>>? _workerCache;

  static Future<List<Venue>> whitbyRestaurants() async {
    try {
      return await (_workerCache ??= _loadWhitby());
    } catch (_) {
      _workerCache = null;
      rethrow;
    }
  }

  static Future<List<Venue>> _loadWhitby() async {
    final response = await http
        .get(Uri.parse(_worker))
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw StateError('Could not load Whitby restaurants');
    }
    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    return (payload['restaurants'] as List)
        .map((item) {
          final row = item as Map<String, dynamic>;
          return Venue.fromJson({
            ...row,
            'id': 'whitby:${row['id']}',
            'lng': row['lon'],
          });
        })
        .toList(growable: false);
  }

  static Future<List<Venue>> search(
    String query,
    double lat,
    double lng, {
    bool area = false,
  }) async {
    final results = await _get('/places', {
      'q': query,
      'lat': '$lat',
      'lng': '$lng',
      'area': '$area',
    }) as List;
    return results
        .map((row) => Venue.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  static Future<Venue> details(String id) async {
    if (id.startsWith('sample-')) {
      return Venue.samples.firstWhere((venue) => venue.id == id);
    }
    if (id.startsWith('whitby:')) {
      return (await whitbyRestaurants()).firstWhere((venue) => venue.id == id);
    }
    return Venue.fromJson(
      await _get('/places/$id', {}) as Map<String, dynamic>,
    );
  }

  static Future<dynamic> _get(String path, Map<String, String> query) async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null) throw StateError('Sign in to search live places');
    final response = await http
        .get(
          Uri.parse('$endpoint$path').replace(queryParameters: query),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw StateError('Could not load restaurants');
    }
    return jsonDecode(response.body);
  }
}
