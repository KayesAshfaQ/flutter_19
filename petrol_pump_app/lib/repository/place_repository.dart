import 'package:geolocator/geolocator.dart';
import 'package:petrol_pump_app/core/api_service.dart';
import 'package:petrol_pump_app/models/place_details.dart';

import '../models/place.dart';

class PlaceRepository {
  final ApiService _apiService;

  PlaceRepository({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  Future<List<Place>> fetchNearbyPetrolPumps(Position position) async {
    const String apiKey = 'AIzaSyBLAxcdILnWuDn2a2ilspGfWNA64-hZZ-g';
    final url =
        'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=${position.latitude},${position.longitude}&radius=10000&type=gas_station&key=$apiKey';

    try {
      final data = await _apiService.get(url);

      final result = data['results'] as List<dynamic>;
      return result.map((json) => Place.fromJson(json)).toList();
    } on Exception catch (e) {
      throw Exception('Error fatching petrol pumps');
    }
  }

  Future<PlaceDetails> fetchPlaceDetails(String placeId) async {
    const String apiKey = 'AIzaSyBLAxcdILnWuDn2a2ilspGfWNA64-hZZ-g';
    final url =
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$apiKey';

    try {
      final data = await _apiService.get(url);

      final result = data['result'] as Map<String, dynamic>?;

      if (result == null) throw Exception('Place not found');

      return PlaceDetails.fromJson(result);
    } on Exception catch (e) {
      throw Exception('Error fatching petrol pump details');
    }
  }
}
