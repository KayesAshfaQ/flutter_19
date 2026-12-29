enum TripBudget {
  low,
  moderate,
  high;

  String get label => switch (this) {
    TripBudget.low => 'Low',
    TripBudget.moderate => 'Moderate',
    TripBudget.high => 'High',
  };

  String get promptDescription => switch (this) {
    TripBudget.low => 'Low (budget-friendly: affordable stays or hostels, street food and casual dining, free or low-cost activities)',
    TripBudget.moderate => 'Moderate (mid-range hotels, local restaurants, balanced mix of paid attractions and free experiences)',
    TripBudget.high => 'High (luxury stays, fine dining, private or curated premium experiences)',
  };

  static TripBudget fromName(String? value) {
    return switch (value?.toLowerCase().trim()) {
      "low" => TripBudget.low,
      "high" => TripBudget.high,
      "moderate" || _ => TripBudget.moderate,
    };
  }
}

class TripPlanRequest {
  const TripPlanRequest({
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
  });

  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final TripBudget budget;

  int get dayCount {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return end.difference(start).inDays + 1;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TripPlanRequest &&
        other.destination == destination &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.budget == budget;
  }

  @override
  int get hashCode => Object.hash(destination, startDate, endDate, budget);

  @override
  String toString() {
    return 'TripPlanRequest(destination: $destination, startDate: $startDate, '
        'endDate: $endDate, budget: $budget)';
  }
}
