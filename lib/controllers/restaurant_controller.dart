
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/location_model.dart';
import '../models/restaurant_model.dart';

abstract final class RestaurantController {
  static const String url =
      "https://backend-worker.an-le-f2f.workers.dev/";

  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Fetch restaurant data from the API
  static Future<List<RestaurantModel>> fetchRestaurants() async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load restaurants (Status: ${response.statusCode})',
      );
    }

    final Map<String, dynamic> data =
    jsonDecode(response.body) as Map<String, dynamic>;

    final List<dynamic> restaurantList =
        data['restaurants'] as List<dynamic>? ?? [];

    return restaurantList
        .map((item) => RestaurantModel.fromJson(
      item as Map<String, dynamic>,
    ))
        .toList();
  }

  // Fetch restaurant locations from the API
  static Future<List<LocationModel>> fetchRestaurantLocations() async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load restaurants (Status: ${response.statusCode})',
      );
    }

    final Map<String, dynamic> data =
    jsonDecode(response.body) as Map<String, dynamic>;

    final List<dynamic> restaurantList =
        data['restaurants'] as List<dynamic>? ?? [];

    return restaurantList
        .map((item) => LocationModel.fromJson(
      item as Map<String, dynamic>,
    ))
        .toList();
  }

  // Upload restaurants to the Firebase restaurants collection
  static Future<void> uploadRestaurantsToFirebase() async {
    try {
      // Fetch restaurants from the API
      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load restaurants (Status: ${response.statusCode})',
        );
      }

      final Map<String, dynamic> data =
      jsonDecode(response.body) as Map<String, dynamic>;

      final List<dynamic> restaurantList =
          data['restaurants'] as List<dynamic>? ?? [];

      const int batchSize = 450;

      // Process restaurants in batches
      for (int i = 0; i < restaurantList.length; i += batchSize) {
        final batch = _firestore.batch();

        final chunk = restaurantList.skip(i).take(batchSize);

        for (final item in chunk) {
          final restaurant = item as Map<String, dynamic>;

          final String restaurantId =
              restaurant['restaurantId']?.toString() ?? '';

          if (restaurantId.isEmpty) {
            continue;
          }

          final String name =
              restaurant['name'] as String? ?? 'Unknown Restaurant';

          final documentRef = _firestore
              .collection('restaurants')
              .doc(restaurantId);

          // Preserve existing reviews and posts when updating
          final existingDocument = await documentRef.get();
          final existingData = existingDocument.data();

          final double reviewStars =
              (existingData?['reviewStars'] as num?)?.toDouble() ?? 0.0;

          final List<String> posts =
          List<String>.from(existingData?['posts'] ?? []);

          batch.set(
            documentRef,
            {
              'restaurantId': restaurantId,
              'name': name,
              'reviewStars': reviewStars,
              'posts': posts,
            },
            SetOptions(merge: true),
          );
        }

        await batch.commit();
      }

      print(
        'Successfully uploaded ${restaurantList.length} restaurants to Firebase.',
      );
    } catch (e) {
      print('Error uploading restaurants to Firebase: $e');
      rethrow;
    }
  }
}
