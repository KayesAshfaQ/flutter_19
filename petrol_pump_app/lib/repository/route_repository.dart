import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:petrol_pump_app/core/api_service.dart';
import 'package:petrol_pump_app/models/route_response.dart';

class RouteRepository {
  final ApiService _apiService;

  RouteRepository({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  Future<RouteResponse> fetchRoute(LatLng origin, LatLng destination) async {
    final url =
        'http://router.project-osrm.org/route/v1/driving/${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}?geometries=geojson';

    try {
      final data = await _apiService.get(url);

      return RouteResponse.fromMap(data);
    } on Exception catch (e) {
      throw Exception('Error fatching petrol pumps');
    }
  }
}
