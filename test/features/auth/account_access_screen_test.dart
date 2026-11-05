import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/auth/presentation/account_access_screen.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    SocialAuthRepository? repository,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (repository != null)
            authRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const AccountAccessScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'unconfigured Google sign-in is disabled and shows setup notice',
    (tester) async {
      await pump(tester);
      expect(find.textContaining('Account setup needed'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('google-sign-in')))
            .onPressed,
        isNull,
      );
      expect(find.byType(TextField), findsNothing);
    },
  );

  testWidgets(
    'Google launches without creating a session and allows cancellation',
    (tester) async {
      final auth = FakeSocialAuth();
      await pump(tester, repository: auth);
      await tester.tap(find.byKey(const Key('google-sign-in')));
      await tester.pumpAndSettle();
      expect(auth.googleCalls, 1);
      expect(auth.currentUser, isNull);
      expect(find.textContaining('Complete Google sign-in'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('google-sign-in')))
            .onPressed,
        isNull,
      );
      await tester.ensureVisible(find.text('I closed the sign-in browser'));
      await tester.tap(find.text('I closed the sign-in browser'));
      await tester.pumpAndSettle();
      expect(auth.currentUser, isNull);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('google-sign-in')))
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets('Google failure shows a retryable error without signing in', (
    tester,
  ) async {
    final auth = FakeSocialAuth()..failure = true;
    await pump(tester, repository: auth);
    await tester.tap(find.byKey(const Key('google-sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Could not open Google sign-in.'), findsOneWidget);
    expect(auth.currentUser, isNull);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('google-sign-in')))
          .onPressed,
      isNotNull,
    );
  });
}

class FakeSocialAuth implements SocialAuthRepository {
  int googleCalls = 0;
  bool failure = false;
  @override
  bool get isConfigured => true;
  @override
  AuthUser? get currentUser => null;
  @override
  Stream<AuthUser?> get authStateChanges => const Stream.empty();
  @override
  bool get isPasswordRecovery => false;
  @override
  Future<void> signInWithGoogle() async {
    googleCalls++;
    if (failure) throw const AuthFailure('Could not open Google sign-in.');
  }

  @override
  Future<void> signInWithApple() async {}
  @override
  Future<void> signIn(String email, String password) async =>
      throw UnimplementedError();
  @override
  Future<bool> signUp(String email, String password) async =>
      throw UnimplementedError();
  @override
  Future<void> sendPasswordReset(String email) async =>
      throw UnimplementedError();
  @override
  Future<void> updatePassword(String password) async =>
      throw UnimplementedError();
  @override
  Future<void> signOut() async {}
}
