class Venue {
  const Venue(
    this.id,
    this.name,
    this.address,
    this.lat,
    this.lng, [
    this.hours = const [],
  ]);

  factory Venue.fromJson(Map<String, dynamic> json) => Venue(
    json['id'] as String,
    json['name'] as String,
    json['address'] as String,
    (json['lat'] as num).toDouble(),
    (json['lng'] as num).toDouble(),
    List<String>.from(json['hours'] as List? ?? const []),
  );

  final String id, name, address;
  final double lat, lng;
  final List<String> hours;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'lat': lat,
    'lng': lng,
    'hours': hours,
  };

  static const samples = [
    Venue(
      'sample-noodle',
      'Golden Noodle',
      'Chinatown · Sample venue',
      43.6528,
      -79.3972,
    ),
    Venue(
      'sample-bistro',
      'Petit Bistro',
      'Entertainment District · Sample venue',
      43.6463,
      -79.3917,
    ),
    Venue(
      'sample-cafe',
      'Roast & Brew',
      'St. Lawrence · Sample venue',
      43.6495,
      -79.3717,
    ),
  ];
}
