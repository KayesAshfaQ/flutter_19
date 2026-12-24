import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:travel_planner_app/feat/auth/model/app_user.dart';

class AuthCancelledException implements Exception {
  const AuthCancelledException();
}

class AuthFailureException implements Exception {
  const AuthFailureException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class AuthService {
  AppUser? get currentUser;

  Stream<AppUser?> get authStateChanges;

  Future<AppUser> signInWithGoogle();

  Future<AppUser> signInAnonymously();

  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    String? serverClientId,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
       _serverClientId = serverClientId ?? _defaultServerClientId;

  static const String _defaultServerClientId =
      '264503575770-83l30uu27hqun9km5gmnom0bd7mb5kpr.apps.googleusercontent.com';

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final String _serverClientId;

  Future<void>? _googleInitFuture;

  Future<void> _ensureGoogleSignInInitialized() {
    return _googleInitFuture ??= _googleSignIn.initialize(
      serverClientId: _serverClientId,
    );
  }

  @override
  AppUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    return user == null ? null : AppUser.fromFirebaseUser(user);
  }

  @override
  Stream<AppUser?> get authStateChanges {
    return _firebaseAuth.authStateChanges().map(
      (user) => user == null ? null : AppUser.fromFirebaseUser(user),
    );
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    try {
      await _ensureGoogleSignInInitialized();
      final GoogleSignInAccount account = await _googleSignIn.authenticate();
      final String? idToken = account.authentication.idToken;
      final authz = await account.authorizationClient.authorizationForScopes(
        const <String>['email'],
      );

      if (idToken == null && authz?.accessToken == null) {
        throw const AuthFailureException(
          'Could not retrieve Google authentication tokens.',
        );
      }

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: authz?.accessToken,
      );
      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      final user = userCredential.user;
      if (user == null) {
        throw const AuthFailureException(
          'Google sign-in failed to return a user.',
        );
      }
      return AppUser.fromFirebaseUser(user);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthCancelledException();
      }
      throw AuthFailureException(_mapGoogleSignInError(e));
    } on FirebaseAuthException catch (e) {
      throw AuthFailureException(_mapFirebaseAuthError(e));
    }
  }

  @override
  Future<AppUser> signInAnonymously() async {
    try {
      final userCredential = await _firebaseAuth.signInAnonymously();
      final user = userCredential.user;
      if (user == null) {
        throw const AuthFailureException(
          'Guest sign-in failed to return a user.',
        );
      }
      return AppUser.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AuthFailureException(_mapFirebaseAuthError(e));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthFailureException(_mapFirebaseAuthError(e));
    }

    if (_googleInitFuture != null) {
      try {
        await _googleSignIn.signOut();
      } catch (_) {
        // Ignore Google sign-out errors (e.g., anonymous sessions).
      }
    }
  }

  String _mapGoogleSignInError(GoogleSignInException e) {
    switch (e.code) {
      case GoogleSignInExceptionCode.interrupted:
        return 'Google sign-in was interrupted. Please try again.';
      case GoogleSignInExceptionCode.clientConfigurationError:
        return 'Google sign-in is not configured correctly for this app.';
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Google sign-in service is unavailable. Please try again later.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Google sign-in UI could not be displayed.';
      case GoogleSignInExceptionCode.userMismatch:
        return 'The selected Google account does not match the current user.';
      case GoogleSignInExceptionCode.canceled:
        return 'Google sign-in was cancelled.';
      case GoogleSignInExceptionCode.unknownError:
        return e.description ?? 'Google sign-in failed. Please try again.';
    }
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled. Contact support.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'invalid-credential':
        return 'Invalid sign-in credentials. Please try again.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
