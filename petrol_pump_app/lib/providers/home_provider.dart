import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petrol_pump_app/models/place.dart';
import 'package:petrol_pump_app/models/place_details.dart';
import 'package:petrol_pump_app/repository/route_repository.dart';

import '../repository/place_repository.dart';

class HomeProvider extends ChangeNotifier {
  GoogleMapController? _mapController;
  LatLng _center = const LatLng(23.7772, 90.3995);
  List<Place> _places = [];
  PlaceDetails? _placeDetails;
  bool _isLoadingDetails = false;
  Set<Polyline> _polylines = {};

  final PlaceRepository _placeRepository;
  final RouteRepository _routeRepository;

  GoogleMapController? get mapController => _mapController;
  LatLng get center => _center;
  List<Place> get places => _places;
  PlaceDetails? get placeDetails => _placeDetails;
  bool get isLoadingDetails => _isLoadingDetails;
  Set<Polyline> get polylines => _polylines;

  HomeProvider({
    PlaceRepository? placeRepository,
    RouteRepository? routeRepository,
  }) : _placeRepository = placeRepository ?? PlaceRepository(),
       _routeRepository = routeRepository ?? RouteRepository();

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
    notifyListeners();
  }

  Future<void> findMyLocation() async {
    bool permissionGranted = await _handleLocationPermission();

    if (permissionGranted) {
      Position position = await Geolocator.getCurrentPosition();
      _center = LatLng(position.latitude, position.longitude);
      notifyListeners();

      await _mapController?.animateCamera(CameraUpdate.newLatLng(_center));
      fetchNearbyPetrolPumps(position);
    }
  }

  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    return true;
  }

  Future<void> fetchNearbyPetrolPumps(Position position) async {
    try {
      _places = await _placeRepository.fetchNearbyPetrolPumps(position);
      notifyListeners();
    } on Exception catch (e) {
      debugPrint('Exception fetchNearbyPetrolPumps: $e');
    }
  }

  Future<void> fetchPetrolPumpDetails(String placeId) async {
    _isLoadingDetails = true;
    _placeDetails = null;
    notifyListeners();

    try {
      if (placeId.isEmpty) {
        throw Exception('Place ID is empty');
      }

      _placeDetails = await _placeRepository.fetchPlaceDetails(placeId);
    } on Exception catch (e) {
      debugPrint('Exception fetchPetrolPumpDetails: $e');
    } finally {
      _isLoadingDetails = false;
      notifyListeners();
    }
  }

  Future<void> fetchRoute(LatLng destination) async {
    try {
      final routeModel = await _routeRepository.fetchRoute(
        _center,
        destination,
      );

      if (routeModel.routes != null &&
          routeModel.routes!.isNotEmpty &&
          routeModel.routes!.first.geometry != null &&
          routeModel.routes!.first.geometry!.coordinates != null &&
          routeModel.routes!.first.geometry!.coordinates!.isNotEmpty) {
        List<LatLng> polyLineCoordinates = routeModel
            .routes!
            .first
            .geometry!
            .coordinates!
            .map((coord) => LatLng(coord[1], coord[0]))
            .toList();

        _polylines = {
          Polyline(
            polylineId: const PolylineId('route'),
            points: polyLineCoordinates,
            width: 4,
            color: Colors.blue,
          ),
        };
        notifyListeners();

        // animate camera to fit the route bounds
        double minLat = polyLineCoordinates.first.latitude;
        double minLng = polyLineCoordinates.first.longitude;
        double maxLat = polyLineCoordinates.first.latitude;
        double maxLng = polyLineCoordinates.first.longitude;

        for (var coord in polyLineCoordinates) {
          if (coord.latitude < minLat) minLat = coord.latitude;
          if (coord.longitude < minLng) minLng = coord.longitude;
          if (coord.latitude > maxLat) maxLat = coord.latitude;
          if (coord.longitude > maxLng) maxLng = coord.longitude;
        }

        LatLngBounds bounds = LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        );

        await _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));

      }
    } on Exception catch (e) {
      debugPrint('Exception fetchPetrolPumpDetails: $e');
    } finally {
      _isLoadingDetails = false;
      notifyListeners();
    }
  }
}
