import 'package:firebase_ai/firebase_ai.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan_request.dart';

class AiServiceException implements Exception {
  const AiServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AiService {
  AiService({this._model, this._contentGenerator});

  static const String modelName = 'gemini-3.5-flash-lite';

  GenerativeModel? _model;
  final Future<String?> Function(String prompt)? _contentGenerator;

  GenerativeModel _getModel() {
    return _model ??= FirebaseAI.googleAI().generativeModel(model: modelName);
  }

  String buildTripPlanPrompt(TripPlanRequest request) {
    final cleanDestination = request.destination.trim();
    final start = _formatDate(request.startDate);
    final end = _formatDate(request.endDate);
    final days = request.dayCount;
    final dateSummary = days == 1
        ? '$start (1 day)'
        : '$start to $end ($days days)';

    return '''
Create a practical, day-by-day travel itinerary with the following details:
- Destination: $cleanDestination
- Travel dates: $dateSummary
- Budget: ${request.budget.promptDescription}

Include daily activities, meal and accommodation suggestions that match the budget tier, and a few quick practical tips. Format the response in clean, readable plain text.
'''.trim();
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<String> generateTripPlan(TripPlanRequest request) async {
    final prompt = buildTripPlanPrompt(request);

    try {
      final String? rawText;
      if (_contentGenerator != null) {
        rawText = await _contentGenerator(prompt);
      } else {
        final response = await _getModel().generateContent([
          Content.text(prompt),
        ]);
        rawText = response.text;
      }

      final itinerary = rawText?.trim();
      if (itinerary == null || itinerary.isEmpty) {
        throw const AiServiceException(
          'No itinerary was generated. Please try again.',
        );
      }

      return itinerary;
    } on AiServiceException {
      rethrow;
    } on FirebaseAIException catch (e) {
      throw AiServiceException(_mapFirebaseAiError(e));
    } on FirebaseAISdkException {
      throw const AiServiceException(
        'Failed to process AI response. Please try again.',
      );
    }
  }

  String _mapFirebaseAiError(FirebaseAIException e) {
    return switch (e) {
      QuotaExceeded() => 'AI request limit reached. Please try again later.',
      ServiceApiNotEnabled() => 'Firebase AI is not enabled for this project.',
      InvalidApiKey() => 'Firebase AI configuration is invalid.',
      UnsupportedUserLocation() =>
        'AI trip planning is not available in your region.',
      ServerException() =>
        'AI service is temporarily unavailable. Please try again.',
      _ =>
        e.message.isNotEmpty
            ? e.message
            : 'Failed to generate trip plan. Please try again.',
    };
  }
}
