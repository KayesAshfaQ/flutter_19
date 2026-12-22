class Place {
  final String name;
  final String placeId;
  final double lat;
  final double lng;

  Place({
    required this.name,
    required this.placeId,
    required this.lat,
    required this.lng,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      name: json['name'] ?? 'Unknown Place',
      placeId: json['place_id'] ?? '',
      lat: json['geometry']?['location']?['lat'],
      lng: json['geometry']?['location']?['lng'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'placeId': placeId, 'lat': lat, 'lng': lng};
  }
}
