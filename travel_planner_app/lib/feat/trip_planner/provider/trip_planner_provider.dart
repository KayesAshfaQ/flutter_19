import 'package:flutter/foundation.dart';
import 'package:travel_planner_app/core/services/ai_service.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan_request.dart';

class TripPlannerProvider extends ChangeNotifier {
  TripPlannerProvider({required this._aiService});

  final AiService _aiService;

  String _destination = '';
  DateTime? _startDate;
  DateTime? _endDate;
  TripBudget? _budget;

  String? _destinationError;
  String? _dateRangeError;
  String? _budgetError;

  bool _isLoading = false;
  TripPlan? _itinerary;
  String? _errorMessage;
  bool _disposed = false;

  String get destination => _destination;

  DateTime? get startDate => _startDate;

  DateTime? get endDate => _endDate;

  bool get hasDateRange => _startDate != null && _endDate != null;

  int? get dayCount {
    if (!hasDateRange) return null;
    return _endDate!.difference(_startDate!).inDays + 1;
  }

  TripBudget? get budget => _budget;

  String? get destinationError => _destinationError;

  String? get dateRangeError => _dateRangeError;

  String? get budgetError => _budgetError;

  bool get isLoading => _isLoading;

  TripPlan? get itinerary => _itinerary;

  String? get errorMessage => _errorMessage;

  void setDestination(String value) {
    _destination = value;
    _destinationError = null;
    _safeNotifyListeners();
  }

  void setDateRange(DateTime start, DateTime end) {
    _startDate = DateTime(start.year, start.month, start.day);
    _endDate = DateTime(end.year, end.month, end.day);
    _dateRangeError = null;
    _safeNotifyListeners();
  }

  void setBudget(TripBudget? value) {
    _budget = value;
    _budgetError = null;
    _safeNotifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      _safeNotifyListeners();
    }
  }

  Future<bool> generateTripPlan() async {
    if (_isLoading) return false;

    _destinationError = _destination.trim().isEmpty
        ? 'Please enter a destination.'
        : null;
    _dateRangeError = !hasDateRange ? 'Please select your travel dates.' : null;
    _budgetError = _budget == null ? 'Please select your budget.' : null;

    if (_destinationError != null ||
        _dateRangeError != null ||
        _budgetError != null) {
      _safeNotifyListeners();
      return false;
    }

    _isLoading = true;
    _itinerary = null;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final request = TripPlanRequest(
        destination: _destination.trim(),
        startDate: _startDate!,
        endDate: _endDate!,
        budget: _budget!,
      );
      _itinerary = await _aiService.generateTripPlan(request);
      return true;
    } on AiServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage =
          'Something went wrong while generating your itinerary. Please try again.';
      return false;
    } finally {
      _isLoading = false;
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
