import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/LocationModel.dart';
import '../models/RestaurantModel.dart';

abstract final class RestaurantController {
  static final String url = "https://backend-worker.an-le-f2f.workers.dev/";

  static Future<List<RestaurantModel>> fetchRestaurants() async {
    final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 12));

    if (response.statusCode == 200) {
      // Decode the outer JSON object: { "city": ..., "restaurants": [...] }
      final Map<String, dynamic> data = json.decode(response.body);

      // Extract the 'restaurants' list and map each item to RestaurantModel
      final List<dynamic> restaurantList = data['restaurants'] ?? [];
      return restaurantList
          .map((item) => RestaurantModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Failed to load restaurants (Status: ${response.statusCode})');
    }
  }
  static Future<List<LocationModel>> fetchRestaurantLocations(String rawJson) async {
    final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 12));

    if (response.statusCode == 200) {
      // Decode the outer JSON object: { "city": ..., "restaurants": [...] }
      final Map<String, dynamic> data = json.decode(response.body);

      // Extract the 'restaurants' list and map each item to RestaurantModel
      final List<dynamic> restaurantList = data['restaurants'] ?? [];
      return restaurantList
          .map((item) => LocationModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Failed to load restaurants (Status: ${response.statusCode})');
    }
  }
}