import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_planner_app/feat/trip_planner/model/trip_plan.dart';

class FirestoreServiceException implements Exception {
  const FirestoreServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class StoreService {
  Future<TripPlan> saveTripPlan({
    required String userId,
    required TripPlan tripPlan,
  });

  Future<List<TripPlan>> getUserTripPlans(String userId);
}

class FirebaseFirestoreService implements StoreService {
  FirebaseFirestoreService({this._firestore});

  FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ??= FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _tripPlansCollection(
    String userId,
  ) {
    return _db.collection('users').doc(userId).collection('trip_plans');
  }

  @override
  Future<TripPlan> saveTripPlan({
    required String userId,
    required TripPlan tripPlan,
  }) async {
    final trimmedUserId = userId.trim();
    if (trimmedUserId.isEmpty) {
      throw const FirestoreServiceException(
        'Sign in to save your itinerary.',
      );
    }

    try {
      final collection = _tripPlansCollection(trimmedUserId);
      final existingId = tripPlan.id?.trim();
      final docRef = (existingId != null && existingId.isNotEmpty)
          ? collection.doc(existingId)
          : collection.doc();
      final planToSave = tripPlan.copyWith(id: docRef.id);
      await docRef.set(planToSave.toMap());
      return planToSave;
    } on FirebaseException catch (e) {
      throw FirestoreServiceException(_mapFirebaseError(e));
    }
  }

  @override
  Future<List<TripPlan>> getUserTripPlans(String userId) async {
    final trimmedUserId = userId.trim();
    if (trimmedUserId.isEmpty) {
      return const <TripPlan>[];
    }

    try {
      final snapshot = await _tripPlansCollection(
        trimmedUserId,
      ).orderBy('createdAt', descending: true).get();

      return snapshot.docs
          .map((doc) => TripPlan.fromMap(doc.data(), id: doc.id))
          .toList(growable: false);
    } on FirebaseException catch (e) {
      throw FirestoreServiceException(_mapFirebaseError(e));
    }
  }

  String _mapFirebaseError(FirebaseException e) {
    return switch (e.code) {
      'permission-denied' =>
        'You do not have permission to access saved trips.',
      'unavailable' =>
        'Cloud Firestore is temporarily unavailable. Please try again.',
      'unauthenticated' => 'Please sign in again to sync your trips.',
      'not-found' => 'The requested trip plan could not be found.',
      _ =>
        e.message?.isNotEmpty == true
            ? e.message!
            : 'Failed to sync trip plans. Please try again.',
    };
  }
}
