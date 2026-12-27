import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner_app/core/services/ai_service.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan_request.dart';
import 'package:travel_planner_app/feat/trip_planner/provider/trip_planner_provider.dart';

class FakeAiService extends AiService {
  FakeAiService({this.onGenerate});

  Future<String> Function(TripPlanRequest request)? onGenerate;
  int callCount = 0;
  TripPlanRequest? lastRequest;

  @override
  Future<String> generateTripPlan(TripPlanRequest request) {
    callCount++;
    lastRequest = request;
    final handler = onGenerate;
    if (handler != null) {
      return handler(request);
    }
    return Future.value('Sample itinerary');
  }
}

void main() {
  late FakeAiService fakeAiService;
  late TripPlannerProvider provider;

  setUp(() {
    fakeAiService = FakeAiService();
    provider = TripPlannerProvider(aiService: fakeAiService);
  });

  tearDown(() {
    provider.dispose();
  });

  test('starts with empty defaults and no errors', () {
    expect(provider.destination, isEmpty);
    expect(provider.startDate, isNull);
    expect(provider.endDate, isNull);
    expect(provider.hasDateRange, isFalse);
    expect(provider.dayCount, isNull);
    expect(provider.budget, isNull);
    expect(provider.destinationError, isNull);
    expect(provider.dateRangeError, isNull);
    expect(provider.budgetError, isNull);
    expect(provider.isLoading, isFalse);
    expect(provider.itinerary, isNull);
    expect(provider.errorMessage, isNull);
  });

  test('validates all three fields without calling AiService', () async {
    final success = await provider.generateTripPlan();

    expect(success, isFalse);
    expect(provider.destinationError, 'Please enter a destination.');
    expect(provider.dateRangeError, 'Please select your travel dates.');
    expect(provider.budgetError, 'Please select your budget.');
    expect(provider.errorMessage, isNull);
    expect(fakeAiService.callCount, 0);
  });

  test('setters clear their respective field errors', () async {
    await provider.generateTripPlan();

    provider.setDestination('Tokyo');
    expect(provider.destinationError, isNull);
    expect(provider.dateRangeError, isNotNull);
    expect(provider.budgetError, isNotNull);

    provider.setDateRange(DateTime(2026, 5, 10, 14), DateTime(2026, 5, 12, 18));
    expect(provider.dateRangeError, isNull);
    expect(provider.startDate, DateTime(2026, 5, 10));
    expect(provider.endDate, DateTime(2026, 5, 12));
    expect(provider.dayCount, 3);
    expect(provider.budgetError, isNotNull);

    provider.setBudget(TripBudget.moderate);
    expect(provider.budgetError, isNull);
    expect(provider.budget, TripBudget.moderate);
  });

  test(
    'generateTripPlan sends TripPlanRequest and stores itinerary',
    () async {
      final completer = Completer<String>();
      fakeAiService.onGenerate = (_) => completer.future;

      provider.setDestination('  Kyoto, Japan  ');
      provider.setDateRange(DateTime(2026, 5, 10), DateTime(2026, 5, 15));
      provider.setBudget(TripBudget.high);

      final future = provider.generateTripPlan();
      expect(provider.isLoading, isTrue);
      expect(fakeAiService.callCount, 1);
      expect(
        fakeAiService.lastRequest,
        TripPlanRequest(
          destination: 'Kyoto, Japan',
          startDate: DateTime(2026, 5, 10),
          endDate: DateTime(2026, 5, 15),
          budget: TripBudget.high,
        ),
      );

      completer.complete('Day 1: Arrive in Kyoto.');
      final success = await future;

      expect(success, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.itinerary, 'Day 1: Arrive in Kyoto.');
      expect(provider.errorMessage, isNull);
    },
  );

  test('regenerating clears previous itinerary while loading', () async {
    provider.setDestination('Lisbon');
    provider.setDateRange(DateTime(2026, 7, 1), DateTime(2026, 7, 3));
    provider.setBudget(TripBudget.low);

    expect(await provider.generateTripPlan(), isTrue);
    expect(provider.itinerary, 'Sample itinerary');

    final completer = Completer<String>();
    fakeAiService.onGenerate = (_) => completer.future;

    final future = provider.generateTripPlan();
    expect(provider.isLoading, isTrue);
    expect(provider.itinerary, isNull);

    completer.complete('Updated itinerary');
    expect(await future, isTrue);
    expect(provider.itinerary, 'Updated itinerary');
  });

  test('AiServiceException sets errorMessage and clearError resets it', () async {
    fakeAiService.onGenerate = (_) async =>
        throw const AiServiceException('Quota reached');

    provider.setDestination('Rome');
    provider.setDateRange(DateTime(2026, 8, 5), DateTime(2026, 8, 7));
    provider.setBudget(TripBudget.moderate);

    final success = await provider.generateTripPlan();

    expect(success, isFalse);
    expect(provider.isLoading, isFalse);
    expect(provider.itinerary, isNull);
    expect(provider.errorMessage, 'Quota reached');

    provider.clearError();
    expect(provider.errorMessage, isNull);
  });
}
