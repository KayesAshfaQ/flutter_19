import 'package:travel_planner_app/feat/trip_planner/model/trip_plan.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan_request.dart';

enum HomeLoadStatus { initial, loading, loaded, error }

class HomeTripSummary {
  const HomeTripSummary({required this.tripPlan});

  factory HomeTripSummary.fromTripPlan(TripPlan tripPlan) {
    return HomeTripSummary(tripPlan: tripPlan);
  }

  final TripPlan tripPlan;

  String? get id => tripPlan.id;

  String get title => tripPlan.title;

  String get destination => tripPlan.destination;

  DateTime get startDate => tripPlan.startDate;

  DateTime get endDate => tripPlan.endDate;

  int get dayCount => tripPlan.dayCount;

  TripBudget get budget => tripPlan.budget;

  String get summary => tripPlan.summary;

  String? get estimatedTotalCost => tripPlan.estimatedTotalCost;

  DateTime get createdAt => tripPlan.createdAt;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeTripSummary && other.tripPlan == tripPlan;
  }

  @override
  int get hashCode => tripPlan.hashCode;
}

class HomeOverviewStats {
  const HomeOverviewStats({
    required this.tripCount,
    required this.totalDays,
    required this.destinationCount,
  });

  factory HomeOverviewStats.fromTrips(List<HomeTripSummary> trips) {
    var totalDays = 0;
    final destinations = <String>{};
    for (final trip in trips) {
      totalDays += trip.dayCount;
      final normalized = trip.destination.trim().toLowerCase();
      if (normalized.isNotEmpty) {
        destinations.add(normalized);
      }
    }
    return HomeOverviewStats(
      tripCount: trips.length,
      totalDays: totalDays,
      destinationCount: destinations.length,
    );
  }

  final int tripCount;
  final int totalDays;
  final int destinationCount;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeOverviewStats &&
        other.tripCount == tripCount &&
        other.totalDays == totalDays &&
        other.destinationCount == destinationCount;
  }

  @override
  int get hashCode => Object.hash(tripCount, totalDays, destinationCount);
}
