import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner_app/core/services/auth_service.dart';
import 'package:travel_planner_app/feat/auth/model/app_user.dart';
import 'package:travel_planner_app/feat/auth/provider/auth_provider.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({AppUser? initialUser}) : _currentUser = initialUser;

  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();

  AppUser? _currentUser;

  Object? googleSignInError;
  Object? anonymousSignInError;
  Object? signOutError;

  AppUser googleUser = const AppUser(
    uid: 'google-123',
    email: 'alice@example.com',
    displayName: 'Alice Traveler',
    isAnonymous: false,
  );

  AppUser anonymousUser = const AppUser(
    uid: 'anon-123',
    isAnonymous: true,
  );

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> get authStateChanges => _controller.stream;

  void emitUser(AppUser? user) {
    _currentUser = user;
    _controller.add(user);
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    final error = googleSignInError;
    if (error != null) throw error;
    emitUser(googleUser);
    return googleUser;
  }

  @override
  Future<AppUser> signInAnonymously() async {
    final error = anonymousSignInError;
    if (error != null) throw error;
    emitUser(anonymousUser);
    return anonymousUser;
  }

  @override
  Future<void> signOut() async {
    final error = signOutError;
    if (error != null) throw error;
    emitUser(null);
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}

void main() {
  late FakeAuthService fakeAuthService;
  late AuthProvider authProvider;

  setUp(() {
    fakeAuthService = FakeAuthService();
    authProvider = AuthProvider(authService: fakeAuthService);
  });

  tearDown(() async {
    authProvider.dispose();
    await fakeAuthService.dispose();
  });

  test('starts unauthenticated when currentUser is null', () {
    expect(authProvider.user, isNull);
    expect(authProvider.isAuthenticated, isFalse);
    expect(authProvider.isLoading, isFalse);
    expect(authProvider.activeAction, isNull);
    expect(authProvider.errorMessage, isNull);
  });

  test('starts authenticated when currentUser is present', () async {
    const existing = AppUser(
      uid: 'existing-1',
      email: 'bob@example.com',
      displayName: 'Bob',
      isAnonymous: false,
    );
    final service = FakeAuthService(initialUser: existing);
    final provider = AuthProvider(authService: service);

    expect(provider.user, existing);
    expect(provider.isAuthenticated, isTrue);

    provider.dispose();
    await service.dispose();
  });

  test('Google sign-in success updates user and clears error', () async {
    final success = await authProvider.signInWithGoogle();

    expect(success, isTrue);
    expect(authProvider.user, fakeAuthService.googleUser);
    expect(authProvider.isAuthenticated, isTrue);
    expect(authProvider.isLoading, isFalse);
    expect(authProvider.errorMessage, isNull);
  });

  test('Google sign-in cancellation returns false with no error', () async {
    fakeAuthService.googleSignInError = const AuthCancelledException();

    final success = await authProvider.signInWithGoogle();

    expect(success, isFalse);
    expect(authProvider.user, isNull);
    expect(authProvider.isLoading, isFalse);
    expect(authProvider.errorMessage, isNull);
  });

  test('Google sign-in failure sets errorMessage', () async {
    fakeAuthService.googleSignInError = const AuthFailureException(
      'Network error. Check your connection and try again.',
    );

    final success = await authProvider.signInWithGoogle();

    expect(success, isFalse);
    expect(authProvider.user, isNull);
    expect(
      authProvider.errorMessage,
      'Network error. Check your connection and try again.',
    );
    expect(authProvider.isLoading, isFalse);
  });

  test('anonymous sign-in success updates user', () async {
    final success = await authProvider.signInAnonymously();

    expect(success, isTrue);
    expect(authProvider.user, fakeAuthService.anonymousUser);
    expect(authProvider.isAuthenticated, isTrue);
    expect(authProvider.errorMessage, isNull);
  });

  test('anonymous sign-in failure sets errorMessage', () async {
    fakeAuthService.anonymousSignInError = const AuthFailureException(
      'This sign-in method is not enabled. Contact support.',
    );

    final success = await authProvider.signInAnonymously();

    expect(success, isFalse);
    expect(authProvider.user, isNull);
    expect(
      authProvider.errorMessage,
      'This sign-in method is not enabled. Contact support.',
    );
  });

  test('signOut clears current user', () async {
    await authProvider.signInAnonymously();
    expect(authProvider.isAuthenticated, isTrue);

    final success = await authProvider.signOut();

    expect(success, isTrue);
    expect(authProvider.user, isNull);
    expect(authProvider.isAuthenticated, isFalse);
    expect(authProvider.errorMessage, isNull);
  });

  test('auth state stream updates notify listeners', () async {
    var notifyCount = 0;
    authProvider.addListener(() => notifyCount++);

    fakeAuthService.emitUser(fakeAuthService.googleUser);
    await pumpEventQueue();

    expect(authProvider.user, fakeAuthService.googleUser);
    expect(notifyCount, 1);

    fakeAuthService.emitUser(null);
    await pumpEventQueue();

    expect(authProvider.user, isNull);
    expect(notifyCount, 2);
  });
}
