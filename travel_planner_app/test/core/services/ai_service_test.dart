import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner_app/core/services/ai_service.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan_request.dart';

void main() {
  final multiDayRequest = TripPlanRequest(
    destination: '  Kyoto, Japan  ',
    startDate: DateTime(2026, 5, 10),
    endDate: DateTime(2026, 5, 15),
    budget: TripBudget.moderate,
  );

  final singleDayRequest = TripPlanRequest(
    destination: 'Paris',
    startDate: DateTime(2026, 6, 1),
    endDate: DateTime(2026, 6, 1),
    budget: TripBudget.low,
  );

  test('uses gemini-3.5-flash-lite model name', () {
    expect(AiService.modelName, 'gemini-3.5-flash-lite');
  });

  test('buildTripPlanPrompt formats multi-day range and budget description', () {
    final service = AiService();

    final prompt = service.buildTripPlanPrompt(multiDayRequest);

    expect(prompt, contains('Destination: Kyoto, Japan'));
    expect(prompt, contains('Travel dates: 2026-05-10 to 2026-05-15 (6 days)'));
    expect(prompt, contains('Budget: ${TripBudget.moderate.promptDescription}'));
  });

  test('buildTripPlanPrompt formats single-day trip properly', () {
    final service = AiService();

    final prompt = service.buildTripPlanPrompt(singleDayRequest);

    expect(prompt, contains('Destination: Paris'));
    expect(prompt, contains('Travel dates: 2026-06-01 (1 day)'));
    expect(prompt, contains('Budget: ${TripBudget.low.promptDescription}'));
  });

  test('buildTripPlanPrompt includes high budget tier description', () {
    final service = AiService();
    final request = TripPlanRequest(
      destination: 'Swiss Alps',
      startDate: DateTime(2026, 12, 20),
      endDate: DateTime(2026, 12, 24),
      budget: TripBudget.high,
    );

    final prompt = service.buildTripPlanPrompt(request);

    expect(prompt, contains('Budget: ${TripBudget.high.promptDescription}'));
  });

  test(
    'generateTripPlan sends built prompt and returns trimmed response',
    () async {
      String? capturedPrompt;
      final service = AiService(
        contentGenerator: (prompt) async {
          capturedPrompt = prompt;
          return '  Day 1: Arrive in Kyoto  ';
        },
      );

      final result = await service.generateTripPlan(multiDayRequest);

      expect(capturedPrompt, contains('Kyoto, Japan'));
      expect(capturedPrompt, contains('2026-05-10 to 2026-05-15 (6 days)'));
      expect(capturedPrompt, contains(TripBudget.moderate.promptDescription));
      expect(result, 'Day 1: Arrive in Kyoto');
    },
  );

  test(
    'generateTripPlan throws AiServiceException on null or blank text',
    () async {
      for (final response in <String?>[null, '', '   \n  ']) {
        final service = AiService(contentGenerator: (_) async => response);

        expect(
          () => service.generateTripPlan(singleDayRequest),
          throwsA(
            isA<AiServiceException>().having(
              (e) => e.message,
              'message',
              'No itinerary was generated. Please try again.',
            ),
          ),
        );
      }
    },
  );

  test('generateTripPlan maps QuotaExceeded to AiServiceException', () async {
    final service = AiService(
      contentGenerator: (_) async => throw QuotaExceeded('limit exceeded'),
    );

    expect(
      () => service.generateTripPlan(multiDayRequest),
      throwsA(
        isA<AiServiceException>().having(
          (e) => e.message,
          'message',
          'AI request limit reached. Please try again later.',
        ),
      ),
    );
  });

  test(
    'generateTripPlan maps ServiceApiNotEnabled to AiServiceException',
    () async {
      final service = AiService(
        contentGenerator: (_) async =>
            throw ServiceApiNotEnabled('projects/test-project'),
      );

      expect(
        () => service.generateTripPlan(multiDayRequest),
        throwsA(
          isA<AiServiceException>().having(
            (e) => e.message,
            'message',
            'Firebase AI is not enabled for this project.',
          ),
        ),
      );
    },
  );
}
