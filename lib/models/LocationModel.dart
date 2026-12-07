
import 'package:maplibre/maplibre.dart';

class LocationModel {
  final String name;
  final double latitude;
  final double longitude;

  LocationModel({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  Geographic get geographic => Geographic(
    lon: longitude,
    lat: latitude,
  );

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      name: json['name']?.toString() ?? 'Unknown Restaurant',
      latitude: (json['lat'] as num).toDouble(),
      longitude: (json['lon'] as num).toDouble(),
    );
  }
}
