import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petrol_pump_app/models/place.dart';
import 'package:petrol_pump_app/models/place_details.dart';

import '../repository/place_repository.dart';

class HomeProvider extends ChangeNotifier {
  GoogleMapController? _mapController;
  LatLng _center = const LatLng(23.7772, 90.3995);
  List<Place> _places = [];
  PlaceDetails? _placeDetails;
  bool _isLoadingDetails = false;

  final PlaceRepository _placeRepository;

  GoogleMapController? get mapController => _mapController;
  LatLng get center => _center;
  List<Place> get places => _places;
  PlaceDetails? get placeDetails => _placeDetails;
  bool get isLoadingDetails => _isLoadingDetails;

  HomeProvider({PlaceRepository? placeRepository})
    : _placeRepository = placeRepository ?? PlaceRepository();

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
}
