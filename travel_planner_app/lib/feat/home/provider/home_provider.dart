import 'package:flutter/foundation.dart';
import 'package:travel_planner_app/core/services/firestore_service.dart';
import 'package:travel_planner_app/feat/home/model/home_trip_summary.dart';

class HomeProvider extends ChangeNotifier {
  HomeProvider({
    required this._firestoreService,
    required this._userId,
  });

  final StoreService _firestoreService;
  final String? _userId;

  HomeLoadStatus _status = HomeLoadStatus.initial;
  List<HomeTripSummary> _trips = const <HomeTripSummary>[];
  bool _isRefreshing = false;
  String? _errorMessage;
  bool _disposed = false;

  HomeLoadStatus get status => _status;

  List<HomeTripSummary> get trips => List.unmodifiable(_trips);

  HomeOverviewStats get stats => HomeOverviewStats.fromTrips(_trips);

  bool get isLoading => _status == HomeLoadStatus.loading;

  bool get isRefreshing => _isRefreshing;

  String? get errorMessage => _errorMessage;

  bool get hasTrips => _trips.isNotEmpty;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      _safeNotifyListeners();
    }
  }

  Future<void> loadTrips({bool silent = false}) async {
    final userId = _userId?.trim();
    if (userId == null || userId.isEmpty) {
      _trips = const <HomeTripSummary>[];
      _status = HomeLoadStatus.loaded;
      _isRefreshing = false;
      _errorMessage = null;
      _safeNotifyListeners();
      return;
    }

    if (silent && _status == HomeLoadStatus.loaded) {
      _isRefreshing = true;
      _errorMessage = null;
      _safeNotifyListeners();
    } else {
      _status = HomeLoadStatus.loading;
      _errorMessage = null;
      _safeNotifyListeners();
    }

    try {
      final plans = await _firestoreService.getUserTripPlans(userId);
      _trips = plans
          .map(HomeTripSummary.fromTripPlan)
          .toList(growable: false);
      _status = HomeLoadStatus.loaded;
      _errorMessage = null;
    } on FirestoreServiceException catch (e) {
      _errorMessage = e.message;
      if (!(silent && _trips.isNotEmpty)) {
        _status = HomeLoadStatus.error;
      }
    } catch (e) {
      debugPrint(e.toString());
      _errorMessage = 'Could not load your trips. Please try again.';
      if (!(silent && _trips.isNotEmpty)) {
        _status = HomeLoadStatus.error;
      }
    } finally {
      _isRefreshing = false;
      _safeNotifyListeners();
    }
  }

  void _safeNotifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
