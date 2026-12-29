import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan_request.dart';

String? _nullableTrimmedString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String _requiredTrimmedString(Object? value, {String fallback = ''}) {
  if (value is! String) return fallback;
  final trimmed = value.trim();
  return trimmed.isEmpty ? fallback : trimmed;
}

String _formatDateOnly(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime _parseDate(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.parse(value);
  }
  throw FormatException('Unsupported date value: $value');
}

class ItineraryActivity {
  final String time;
  final String title;
  final String description;
  final String? location;
  final String? estimatedCost;
  final String? category;

  const ItineraryActivity({
    required this.time,
    required this.title,
    required this.description,
    this.location,
    this.estimatedCost,
    this.category,
  });

  factory ItineraryActivity.fromMap(Map<String, dynamic> map) {
    return ItineraryActivity(
      time: _requiredTrimmedString(map['time']),
      title: _requiredTrimmedString(map['title']),
      description: _requiredTrimmedString(map['description']),
      location: _nullableTrimmedString(map['location']),
      estimatedCost: _nullableTrimmedString(map['estimatedCost']),
      category: _nullableTrimmedString(map['category'])?.toLowerCase(),
    );
  }

  ItineraryActivity copyWith({
    String? time,
    String? title,
    String? description,
    String? location,
    String? estimatedCost,
    String? category,
  }) {
    return ItineraryActivity(
      time: time ?? this.time,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toMap() => {
    'time': time,
    'title': title,
    'description': description,
    if (location != null) 'location': location,
    if (estimatedCost != null) 'estimatedCost': estimatedCost,
    if (category != null) 'category': category,
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ItineraryActivity &&
        other.time == time &&
        other.title == title &&
        other.description == description &&
        other.location == location &&
        other.estimatedCost == estimatedCost &&
        other.category == category;
  }

  @override
  int get hashCode =>
      Object.hash(time, title, description, location, estimatedCost, category);
}

class MealSuggestion {
  final String mealType;
  final String name;
  final String description;
  final String? estimatedCost;

  const MealSuggestion({
    required this.mealType,
    required this.name,
    required this.description,
    this.estimatedCost,
  });

  factory MealSuggestion.fromMap(Map<String, dynamic> map) {
    return MealSuggestion(
      mealType: _requiredTrimmedString(
        map['mealType'],
        fallback: 'meal',
      ).toLowerCase(),
      name: _requiredTrimmedString(map['name']),
      description: _requiredTrimmedString(map['description']),
      estimatedCost: _nullableTrimmedString(map['estimatedCost']),
    );
  }

  MealSuggestion copyWith({
    String? mealType,
    String? name,
    String? description,
    String? estimatedCost,
  }) {
    return MealSuggestion(
      mealType: mealType ?? this.mealType,
      name: name ?? this.name,
      description: description ?? this.description,
      estimatedCost: estimatedCost ?? this.estimatedCost,
    );
  }

  Map<String, dynamic> toMap() => {
    'mealType': mealType,
    'name': name,
    'description': description,
    if (estimatedCost != null) 'estimatedCost': estimatedCost,
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MealSuggestion &&
        other.mealType == mealType &&
        other.name == name &&
        other.description == description &&
        other.estimatedCost == estimatedCost;
  }

  @override
  int get hashCode => Object.hash(mealType, name, description, estimatedCost);
}

class ItineraryDay {
  final int dayNumber;
  final String date;
  final String title;
  final List<ItineraryActivity> activities;
  final List<MealSuggestion> meals;

  const ItineraryDay({
    required this.dayNumber,
    required this.date,
    required this.title,
    required this.activities,
    required this.meals,
  });

  factory ItineraryDay.fromMap(Map<String, dynamic> map) {
    final rawDayNumber = map['dayNumber'];
    final dayNumber = switch (rawDayNumber) {
      final num n => n.toInt(),
      final String s => int.tryParse(s) ?? 1,
      _ => 1,
    };

    final rawActivities = map['activities'];
    final activities = rawActivities is List
        ? rawActivities
              .whereType<Map>()
              .map(
                (entry) =>
                    ItineraryActivity.fromMap(Map<String, dynamic>.from(entry)),
              )
              .toList(growable: false)
        : const <ItineraryActivity>[];

    final rawMeals = map['meals'];
    final meals = rawMeals is List
        ? rawMeals
              .whereType<Map>()
              .map(
                (entry) =>
                    MealSuggestion.fromMap(Map<String, dynamic>.from(entry)),
              )
              .toList(growable: false)
        : const <MealSuggestion>[];

    return ItineraryDay(
      dayNumber: dayNumber,
      date: _requiredTrimmedString(map['date']),
      title: _requiredTrimmedString(map['title']),
      activities: activities,
      meals: meals,
    );
  }

  ItineraryDay copyWith({
    int? dayNumber,
    String? date,
    String? title,
    List<ItineraryActivity>? activities,
    List<MealSuggestion>? meals,
  }) {
    return ItineraryDay(
      dayNumber: dayNumber ?? this.dayNumber,
      date: date ?? this.date,
      title: title ?? this.title,
      activities: activities ?? this.activities,
      meals: meals ?? this.meals,
    );
  }

  Map<String, dynamic> toMap() => {
    'dayNumber': dayNumber,
    'date': date,
    'title': title,
    'activities': activities.map((a) => a.toMap()).toList(growable: false),
    'meals': meals.map((m) => m.toMap()).toList(growable: false),
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ItineraryDay &&
        other.dayNumber == dayNumber &&
        other.date == date &&
        other.title == title &&
        listEquals(other.activities, activities) &&
        listEquals(other.meals, meals);
  }

  @override
  int get hashCode => Object.hash(
    dayNumber,
    date,
    title,
    Object.hashAll(activities),
    Object.hashAll(meals),
  );
}

class AccommodationSuggestion {
  final String name;
  final String type;
  final String area;
  final String priceRange;
  final String description;

  const AccommodationSuggestion({
    required this.name,
    required this.type,
    required this.area,
    required this.priceRange,
    required this.description,
  });

  factory AccommodationSuggestion.fromMap(Map<String, dynamic> map) {
    return AccommodationSuggestion(
      name: _requiredTrimmedString(map['name']),
      type: _requiredTrimmedString(map['type']),
      area: _requiredTrimmedString(map['area']),
      priceRange: _requiredTrimmedString(map['priceRange']),
      description: _requiredTrimmedString(map['description']),
    );
  }

  AccommodationSuggestion copyWith({
    String? name,
    String? type,
    String? area,
    String? priceRange,
    String? description,
  }) {
    return AccommodationSuggestion(
      name: name ?? this.name,
      type: type ?? this.type,
      area: area ?? this.area,
      priceRange: priceRange ?? this.priceRange,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'type': type,
    'area': area,
    'priceRange': priceRange,
    'description': description,
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AccommodationSuggestion &&
        other.name == name &&
        other.type == type &&
        other.area == area &&
        other.priceRange == priceRange &&
        other.description == description;
  }

  @override
  int get hashCode => Object.hash(name, type, area, priceRange, description);
}

class TripPlan {
  final String? id;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final TripBudget budget;
  final String title;
  final String summary;
  final String? estimatedTotalCost;
  final List<ItineraryDay> days;
  final List<AccommodationSuggestion> accommodations;
  final List<String> practicalTips;
  final DateTime createdAt;

  int get dayCount {
    final diff = _dateOnly(endDate).difference(_dateOnly(startDate)).inDays + 1;
    if (diff >= 1) return diff;
    return days.length;
  }

  const TripPlan({
    this.id,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.title,
    required this.summary,
    this.estimatedTotalCost,
    required this.days,
    required this.accommodations,
    required this.practicalTips,
    required this.createdAt,
  });

  factory TripPlan.fromAiJson(
    Map<String, dynamic> json, {
    required TripPlanRequest request,
    DateTime? createdAt,
  }) {
    final title = _requiredTrimmedString(json['title']);
    final days = _parseDays(json['days']);
    if (title.isEmpty || days.isEmpty) {
      throw const FormatException(
        'Invalid itinerary JSON: missing title or days.',
      );
    }

    return TripPlan(
      destination: request.destination.trim(),
      startDate: _dateOnly(request.startDate),
      endDate: _dateOnly(request.endDate),
      budget: request.budget,
      title: title,
      summary: _requiredTrimmedString(json['summary']),
      estimatedTotalCost: _nullableTrimmedString(json['estimatedTotalCost']),
      days: days,
      accommodations: _parseAccommodations(json['accommodations']),
      practicalTips: _parseTips(json['practicalTips']),
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  factory TripPlan.fromMap(Map<String, dynamic> map, {String? id}) {
    return TripPlan(
      id: id ?? _nullableTrimmedString(map['id']),
      destination: _requiredTrimmedString(map['destination']),
      startDate: _dateOnly(_parseDate(map['startDate'])),
      endDate: _dateOnly(_parseDate(map['endDate'])),
      budget: TripBudget.fromName(map['budget'] as String?),
      title: _requiredTrimmedString(map['title']),
      summary: _requiredTrimmedString(map['summary']),
      estimatedTotalCost: _nullableTrimmedString(map['estimatedTotalCost']),
      days: _parseDays(map['days']),
      accommodations: _parseAccommodations(map['accommodations']),
      practicalTips: _parseTips(map['practicalTips']),
      createdAt: _parseDate(map['createdAt']),
    );
  }

  static List<ItineraryDay> _parseDays(Object? raw) {
    if (raw is! List) return const <ItineraryDay>[];
    return raw
        .whereType<Map>()
        .map((entry) => ItineraryDay.fromMap(Map<String, dynamic>.from(entry)))
        .toList(growable: false);
  }

  static List<AccommodationSuggestion> _parseAccommodations(Object? raw) {
    if (raw is! List) return const <AccommodationSuggestion>[];
    return raw
        .whereType<Map>()
        .map(
          (entry) =>
              AccommodationSuggestion.fromMap(Map<String, dynamic>.from(entry)),
        )
        .toList(growable: false);
  }

  static List<String> _parseTips(Object? raw) {
    if (raw is! List) return const <String>[];
    return raw
        .whereType<String>()
        .map((tip) => tip.trim())
        .where((tip) => tip.isNotEmpty)
        .toList(growable: false);
  }

  TripPlan copyWith({
    String? id,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    TripBudget? budget,
    String? title,
    String? summary,
    String? estimatedTotalCost,
    List<ItineraryDay>? days,
    List<AccommodationSuggestion>? accommodations,
    List<String>? practicalTips,
    DateTime? createdAt,
  }) {
    return TripPlan(
      id: id ?? this.id,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      estimatedTotalCost: estimatedTotalCost ?? this.estimatedTotalCost,
      days: days ?? this.days,
      accommodations: accommodations ?? this.accommodations,
      practicalTips: practicalTips ?? this.practicalTips,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'destination': destination,
    'startDate': _formatDateOnly(startDate),
    'endDate': _formatDateOnly(endDate),
    'budget': budget.name,
    'title': title,
    'summary': summary,
    if (estimatedTotalCost != null) 'estimatedTotalCost': estimatedTotalCost,
    'days': days.map((d) => d.toMap()).toList(growable: false),
    'accommodations': accommodations
        .map((a) => a.toMap())
        .toList(growable: false),
    'practicalTips': practicalTips,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TripPlan &&
        other.id == id &&
        other.destination == destination &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.budget == budget &&
        other.title == title &&
        other.summary == summary &&
        other.estimatedTotalCost == estimatedTotalCost &&
        listEquals(other.days, days) &&
        listEquals(other.accommodations, accommodations) &&
        listEquals(other.practicalTips, practicalTips) &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    destination,
    startDate,
    endDate,
    budget,
    title,
    summary,
    estimatedTotalCost,
    Object.hashAll(days),
    Object.hashAll(accommodations),
    Object.hashAll(practicalTips),
    createdAt,
  );
}
