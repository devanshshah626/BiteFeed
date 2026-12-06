import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/LocationModel.dart';
import '../models/RestaurantModel.dart';

abstract final class RestaurantController {
  static const String url = "https://backend-worker.an-le-f2f.workers.dev/";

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
        .map((item) => RestaurantModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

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
        .map((item) => LocationModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
