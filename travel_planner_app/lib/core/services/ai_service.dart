import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan.dart';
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

  static final Schema tripPlanResponseSchema = Schema.object(
    properties: {
      'title': Schema.string(
        description: 'A catchy, concise title for the trip itinerary.',
      ),
      'summary': Schema.string(
        description: 'A 2-3 sentence overview of the trip experience.',
      ),
      'estimatedTotalCost': Schema.string(
        description: 'Estimated total budget range per person.',
        nullable: true,
      ),
      'days': Schema.array(
        description: 'Ordered day-by-day itinerary covering every travel day.',
        items: Schema.object(
          properties: {
            'dayNumber': Schema.integer(description: '1-based day index.'),
            'date': Schema.string(description: 'Date in YYYY-MM-DD format.'),
            'title': Schema.string(description: 'Short theme for the day.'),
            'activities': Schema.array(
              items: Schema.object(
                properties: {
                  'time': Schema.string(
                    description: 'Suggested start time, e.g., 09:00 AM.',
                  ),
                  'title': Schema.string(description: 'Concise activity name.'),
                  'description': Schema.string(
                    description: 'Brief practical description of the activity.',
                  ),
                  'location': Schema.string(
                    description: 'Venue, neighborhood, or landmark.',
                    nullable: true,
                  ),
                  'estimatedCost': Schema.string(
                    description: 'Approximate cost per person or Free.',
                    nullable: true,
                  ),
                  'category': Schema.enumString(
                    enumValues: const [
                      'sightseeing',
                      'food',
                      'culture',
                      'nature',
                      'shopping',
                      'transport',
                      'relaxation',
                      'nightlife',
                      'other',
                    ],
                    nullable: true,
                  ),
                },
                optionalProperties: const [
                  'location',
                  'estimatedCost',
                  'category',
                ],
              ),
            ),
            'meals': Schema.array(
              items: Schema.object(
                properties: {
                  'mealType': Schema.enumString(
                    enumValues: const ['breakfast', 'lunch', 'dinner', 'snack'],
                  ),
                  'name': Schema.string(
                    description: 'Dish or restaurant suggestion.',
                  ),
                  'description': Schema.string(
                    description: 'Why this meal fits the itinerary and budget.',
                  ),
                  'estimatedCost': Schema.string(
                    description: 'Approximate meal cost per person.',
                    nullable: true,
                  ),
                },
                optionalProperties: const ['estimatedCost'],
              ),
            ),
          },
        ),
      ),
      'accommodations': Schema.array(
        description: 'Recommended places to stay matching the budget tier.',
        items: Schema.object(
          properties: {
            'name': Schema.string(description: 'Accommodation name.'),
            'type': Schema.string(
              description: 'Type such as Hotel, Hostel, Ryokan, or Resort.',
            ),
            'area': Schema.string(description: 'Neighborhood or district.'),
            'priceRange': Schema.string(
              description: 'Approximate nightly price range.',
            ),
            'description': Schema.string(
              description: 'Short reason it fits this trip.',
            ),
          },
        ),
      ),
      'practicalTips': Schema.array(
        description: 'Concise, actionable travel tips for the destination.',
        items: Schema.string(),
      ),
    },
    optionalProperties: const ['estimatedTotalCost'],
  );

  GenerativeModel? _model;
  final Future<String?> Function(String prompt)? _contentGenerator;

  GenerativeModel _getModel() {
    return _model ??= FirebaseAI.googleAI().generativeModel(
      model: modelName,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: tripPlanResponseSchema,
      ),
    );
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

Return ONLY a valid JSON object matching the response schema (no markdown code fences or extra commentary).
Include:
- title and summary
- estimatedTotalCost per person
- days: exactly $days day entries covering every date from $start to $end, each with timed activities (including location, estimatedCost, and category) and meal suggestions (breakfast, lunch, dinner, or snack)
- accommodations: 2-3 suggestions matching the budget tier
- practicalTips: 3-6 concise, actionable tips
'''
        .trim();
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<TripPlan> generateTripPlan(TripPlanRequest request) async {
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

      final payload = rawText?.trim();
      if (payload == null || payload.isEmpty) {
        throw const AiServiceException(
          'No itinerary was generated. Please try again.',
        );
      }

      final jsonString = _extractJsonPayload(payload);
      final decoded = jsonDecode(jsonString);

      if (decoded is! Map) {
        throw const FormatException('Expected top-level JSON object');
      }

      return TripPlan.fromAiJson(
        Map<String, dynamic>.from(decoded),
        request: request,
        createdAt: DateTime.now(),
      );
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

  String _extractJsonPayload(String raw) {
    final trimmed = raw.trim();
    final fenceMatch = RegExp(
      r'^```(?:json)?\s*([\s\S]*?)\s*```$',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (fenceMatch != null) {
      return fenceMatch.group(1)!.trim();
    }
    return trimmed;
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
