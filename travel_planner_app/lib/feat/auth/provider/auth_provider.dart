import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:travel_planner_app/core/services/auth_service.dart';
import 'package:travel_planner_app/feat/auth/model/app_user.dart';

enum AuthAction { google, anonymous, signOut }

class AuthProvider extends ChangeNotifier {
  AuthProvider({required AuthService authService})
    : _authService = authService,
      _user = authService.currentUser {
    _authSubscription = _authService.authStateChanges.listen((user) {
      if (_user != user) {
        _user = user;
        _safeNotifyListeners();
      }
    });
  }

  final AuthService _authService;
  StreamSubscription<AppUser?>? _authSubscription;

  AppUser? _user;
  AuthAction? _activeAction;
  String? _errorMessage;
  bool _disposed = false;

  AppUser? get user => _user;

  bool get isAuthenticated => _user != null;

  bool get isLoading => _activeAction != null;

  AuthAction? get activeAction => _activeAction;

  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      _safeNotifyListeners();
    }
  }

  Future<bool> signInWithGoogle() async {
    if (isLoading) return false;
    _activeAction = AuthAction.google;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      _user = await _authService.signInWithGoogle();
      return true;
    } on AuthCancelledException {
      return false;
    } on AuthFailureException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage =
          'Something went wrong during Google sign-in. Please try again.';
      return false;
    } finally {
      _activeAction = null;
      _safeNotifyListeners();
    }
  }

  Future<bool> signInAnonymously() async {
    if (isLoading) return false;
    _activeAction = AuthAction.anonymous;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      _user = await _authService.signInAnonymously();
      return true;
    } on AuthFailureException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage =
          'Something went wrong signing in as guest. Please try again.';
      return false;
    } finally {
      _activeAction = null;
      _safeNotifyListeners();
    }
  }

  Future<bool> signOut() async {
    if (isLoading) return false;
    _activeAction = AuthAction.signOut;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      await _authService.signOut();
      _user = null;
      return true;
    } on AuthFailureException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong signing out. Please try again.';
      return false;
    } finally {
      _activeAction = null;
      _safeNotifyListeners();
    }
  }

  void _safeNotifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _authSubscription?.cancel();
    super.dispose();
  }
}
