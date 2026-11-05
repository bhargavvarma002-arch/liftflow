import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

class SupabaseAuthRepository implements SocialAuthRepository {
  SupabaseAuthRepository({
    required this.client,
    required this.redirectUrl,
    this.appleEnabled = false,
  });

  final SupabaseClient? client;
  final String redirectUrl;
  final bool appleEnabled;
  bool _isPasswordRecovery = false;

  @override
  bool get isConfigured => client != null;

  @override
  AuthUser? get currentUser => _mapUser(client?.auth.currentUser);

  @override
  bool get isPasswordRecovery => _isPasswordRecovery;

  @override
  Stream<AuthUser?> get authStateChanges =>
      client?.auth.onAuthStateChange.map((state) {
        if (state.event == AuthChangeEvent.passwordRecovery) {
          _isPasswordRecovery = true;
        } else if (state.event == AuthChangeEvent.signedOut) {
          _isPasswordRecovery = false;
        }
        return _mapUser(state.session?.user);
      }) ??
      const Stream.empty();

  @override
  Future<void> signIn(String email, String password) => _perform(() async {
    await _configuredClient.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    _isPasswordRecovery = false;
  });

  /// Supabase may create the user without creating a session when email
  /// confirmation is enabled. The UI must then wait for confirmation/sign-in.
  @override
  Future<bool> signUp(String email, String password) => _perform(() async {
    final response = await _configuredClient.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: redirectUrl,
    );
    return response.session != null;
  });

  @override
  Future<void> sendPasswordReset(String email) => _perform(() async {
    await _configuredClient.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: redirectUrl,
    );
  });

  @override
  Future<void> updatePassword(String password) => _perform(() async {
    await _configuredClient.auth.updateUser(UserAttributes(password: password));
    _isPasswordRecovery = false;
  });

  @override
  Future<void> signOut() => _perform(() async {
    await _configuredClient.auth.signOut();
    _isPasswordRecovery = false;
  });

  @override
  Future<void> signInWithGoogle() => _perform(() async {
    final launched = await _configuredClient.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectUrl,
      scopes: 'openid email profile',
      queryParams: const {'prompt': 'select_account'},
    );
    if (!launched) {
      throw const AuthFailure('Could not open Google sign-in. Please try again.');
    }
    // Launching a browser does not authenticate. The SDK verifies the PKCE
    // callback and emits a session before routing grants account access.
  });

  @override
  Future<void> signInWithApple() => _perform(() async {
    if (!appleEnabled) {
      throw const AuthFailure('Apple sign-in is not available in this build.');
    }
    final launched = await _configuredClient.auth.signInWithOAuth(
      OAuthProvider.apple,
      redirectTo: redirectUrl,
    );
    if (!launched) {
      throw const AuthFailure(
        'Could not open Apple sign-in. Please try again.',
      );
    }
    // The browser callback and Supabase session stream establish sign-in.
  });

  SupabaseClient get _configuredClient {
    final client = this.client;
    if (client == null) {
      throw const AuthFailure(
        'Sign-in is unavailable until account setup is complete.',
      );
    }
    return client;
  }

  Future<T> _perform<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on AuthFailure {
      rethrow;
    } on AuthException catch (error) {
      throw AuthFailure(_friendlyAuthError(error));
    } catch (_) {
      throw const AuthFailure(
        'We could not connect. Check your connection and try again.',
      );
    }
  }

  static AuthUser? _mapUser(User? user) =>
      user == null ? null : AuthUser(id: user.id, email: user.email);

  static String _friendlyAuthError(AuthException error) {
    // Never echo server messages, request payloads or tokens into the UI/logs.
    final message = error.message.toLowerCase();
    if (message.contains('invalid login') ||
        message.contains('invalid credentials')) {
      return 'Check your email and password, then try again.';
    }
    if (message.contains('email not confirmed')) {
      return 'Confirm your email address before signing in.';
    }
    if (message.contains('rate limit') || error.statusCode == '429') {
      return 'Too many attempts. Please wait a moment before trying again.';
    }
    if (message.contains('password') &&
        (message.contains('weak') || message.contains('least'))) {
      return 'Choose a stronger password with at least 8 characters.';
    }
    if (message.contains('expired') || message.contains('invalid token')) {
      return 'This link has expired. Request a new link and try again.';
    }
    return 'We could not complete that request. Please try again.';
  }
}
