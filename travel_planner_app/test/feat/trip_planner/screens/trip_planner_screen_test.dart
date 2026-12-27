import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:travel_planner_app/core/services/ai_service.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan_request.dart';
import 'package:travel_planner_app/feat/trip_planner/screens/trip_planner_screen.dart';

import '../provider/trip_planner_provider_test.dart';

void main() {
  Widget buildSubject(AiService aiService) {
    return MaterialApp(
      home: TripPlannerScreen(
        aiService: aiService,
        nowProvider: () => DateTime(2026, 5, 10),
      ),
    );
  }

  Future<void> selectMay10To15(WidgetTester tester) async {
    await tester.tap(find.text('Select travel dates'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('10').first);
    await tester.pump();
    await tester.tap(find.text('15').first);
    await tester.pump();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('renders destination, date range, budget segments, and button', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject(FakeAiService()));

    expect(find.text('Trip Planner'), findsOneWidget);
    expect(find.text('Where do you want to go?'), findsOneWidget);
    expect(find.text('When are you travelling?'), findsOneWidget);
    expect(find.text('Select travel dates'), findsOneWidget);
    expect(find.text('What is your budget?'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);
    expect(find.text('Moderate'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    expect(find.text('Generate Itinerary with AI'), findsOneWidget);
  });

  testWidgets('validates empty fields without calling AiService', (
    tester,
  ) async {
    final service = FakeAiService();

    await tester.pumpWidget(buildSubject(service));
    await tester.tap(find.text('Generate Itinerary with AI'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a destination.'), findsOneWidget);
    expect(find.text('Please select your travel dates.'), findsOneWidget);
    expect(find.text('Please select your budget.'), findsOneWidget);
    expect(service.callCount, 0);
  });

  testWidgets('shows loading state and displays generated itinerary', (
    tester,
  ) async {
    final completer = Completer<String>();
    final service = FakeAiService(onGenerate: (_) => completer.future);

    await tester.pumpWidget(buildSubject(service));

    await tester.enterText(
      find.widgetWithText(TextField, 'Where do you want to go?'),
      'Tokyo, Japan',
    );
    await selectMay10To15(tester);
    await tester.tap(find.text('Moderate'));
    await tester.pump();

    await tester.tap(find.text('Generate Itinerary with AI'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(service.callCount, 1);
    expect(
      service.lastRequest,
      TripPlanRequest(
        destination: 'Tokyo, Japan',
        startDate: DateTime(2026, 5, 10),
        endDate: DateTime(2026, 5, 15),
        budget: TripBudget.moderate,
      ),
    );

    completer.complete('Day 1: Explore Shinjuku and Shibuya.');
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Your Itinerary'), findsOneWidget);
    expect(find.text('Day 1: Explore Shinjuku and Shibuya.'), findsOneWidget);
  });

  testWidgets('shows SnackBar when AiService throws AiServiceException', (
    tester,
  ) async {
    final service = FakeAiService(
      onGenerate: (_) async => throw const AiServiceException('Quota reached'),
    );

    await tester.pumpWidget(buildSubject(service));

    await tester.enterText(
      find.widgetWithText(TextField, 'Where do you want to go?'),
      'Rome',
    );
    await selectMay10To15(tester);
    await tester.tap(find.text('Low'));
    await tester.pump();

    await tester.tap(find.text('Generate Itinerary with AI'));
    await tester.pumpAndSettle();

    expect(find.text('Quota reached'), findsOneWidget);
    expect(find.text('Your Itinerary'), findsNothing);
  });
}
