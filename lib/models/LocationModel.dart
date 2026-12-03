class LocationModel {
  String name;
  double latitude;
  double longitude;

  LocationModel(this.name, this.latitude, this.longitude);

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      json['name']?.toString() ?? 'Unknown',
      double.tryParse((json['lat'] ?? json['latitude']).toString()) ?? 0.0,
      double.tryParse((json['lon'] ?? json['longitude']).toString()) ?? 0.0,
    );
  }
}