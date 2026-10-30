class AuthUser {
  const AuthUser({required this.id, this.email});

  final String id;
  final String? email;
}

enum AuthFlowEvent { signedIn, signedOut, passwordRecovery, tokenRefreshed }

/// The only authentication boundary used by the app. A successful UI action is
/// never used as a substitute for the provider's authenticated session stream.
abstract interface class AuthRepository {
  bool get isConfigured;
  AuthUser? get currentUser;
  Stream<AuthUser?> get authStateChanges;
  bool get isPasswordRecovery;

  Future<void> signIn(String email, String password);
  Future<bool> signUp(String email, String password);
  Future<void> sendPasswordReset(String email);
  Future<void> updatePassword(String password);
  Future<void> signOut();
  Future<void> signInWithApple();
}

/// Social account access used by the initial release. Legacy password methods
/// remain available to controlled migration tooling, never to the initial UI.
abstract interface class SocialAuthRepository implements AuthRepository {
  Future<void> signInWithGoogle();
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class UnconfiguredAuthRepository implements SocialAuthRepository {
  const UnconfiguredAuthRepository();

  static const _failure = AuthFailure(
    'Sign-in is unavailable until account setup is complete.',
  );

  @override
  bool get isConfigured => false;

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> get authStateChanges => const Stream.empty();

  @override
  bool get isPasswordRecovery => false;

  @override
  Future<void> signIn(String email, String password) async => throw _failure;

  @override
  Future<bool> signUp(String email, String password) async => throw _failure;

  @override
  Future<void> sendPasswordReset(String email) async => throw _failure;

  @override
  Future<void> updatePassword(String password) async => throw _failure;

  @override
  Future<void> signOut() async => throw _failure;

  @override
  Future<void> signInWithApple() async => throw _failure;

  @override
  Future<void> signInWithGoogle() async => throw _failure;
}

String? validateAuthEmail(String? value) {
  final email = value?.trim() ?? '';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid email address.';
  }
  return null;
}

String? validateNewPassword(String? value) {
  if ((value ?? '').length < 8) {
    return 'Use at least 8 characters.';
  }
  return null;
}
