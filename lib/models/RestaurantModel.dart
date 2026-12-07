import 'package:maplibre/maplibre.dart';

class RestaurantModel {
  String id;
  String name;
  String city;
  String address;
  String cuisine;
  double latitude;
  double longitude;

  RestaurantModel(
    this.id,
    this.name,
    this.city,
    this.address,
    this.cuisine,
    this.latitude,
    this.longitude,
  );
  Geographic get geographic => Geographic(
    lon: longitude,
    lat: latitude,
  );
  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      json['id']?.toString() ?? '',
      json['name']?.toString() ?? '',
      json['city']?.toString() ?? '',
      json['address']?.toString() ?? '',
      json['cuisine']?.toString() ?? '',
      double.tryParse((json['lat'] ?? json['latitude']).toString()) ?? 0.0,
      double.tryParse((json['lon'] ?? json['longitude']).toString()) ?? 0.0,
    );
  }
}
