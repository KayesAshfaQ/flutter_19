class PlaceDetails {
  final String formattedAddress;
  final String formattedPhoneNumber;
  final double rating;
  final int userRatingsTotal;
  final bool openNow;

  const PlaceDetails({
    required this.formattedAddress,
    required this.formattedPhoneNumber,
    required this.rating,
    required this.userRatingsTotal,
    required this.openNow,
  });

  factory PlaceDetails.fromJson(Map<String, dynamic> json) {
    return PlaceDetails(
      formattedAddress:
          json['formatted_address'] as String? ?? "Address not available",
      formattedPhoneNumber:
          json['formatted_phone_number'] as String? ??
          "Phone number not available",
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      userRatingsTotal: (json['user_ratings_total'] as num?)?.toInt() ?? 0,
      openNow: json['opening_hours']?['open_now'] as bool? ?? false,
    );
  }
}
