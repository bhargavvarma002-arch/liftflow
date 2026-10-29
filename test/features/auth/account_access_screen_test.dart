import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/auth/presentation/account_access_screen.dart';

void main() {
  testWidgets('unconfigured auth explains setup and disables sign-in', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const AccountAccessScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Account setup needed'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(find.text('Continue with Apple'), findsNothing);
  });

  testWidgets('sign-in submits exact password and trimmed email', (
    tester,
  ) async {
    final repository = _TestAuthRepository();
    addTearDown(repository.dispose);
    await _pump(tester, repository);

    await tester.enterText(
      find.byKey(const Key('auth-email')),
      ' lifter@test.dev ',
    );
    await tester.enterText(
      find.byKey(const Key('auth-password')),
      ' keep spaces ',
    );
    await _tap(tester, 'SIGN IN');

    expect(repository.signInCalls, [('lifter@test.dev', ' keep spaces ')]);
    // Repository session events, not the button handler, are the auth source.
    expect(repository.currentUser, isNull);
    expect(find.text('YOUR STRONGER STARTS HERE'), findsOneWidget);
  });

  testWidgets('invalid form and failed sign-in do not authenticate', (
    tester,
  ) async {
    final repository = _TestAuthRepository()
      ..failure = const AuthFailure('Check your email and password.');
    addTearDown(repository.dispose);
    await _pump(tester, repository);
    await _tap(tester, 'SIGN IN');
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(repository.signInCalls, isEmpty);

    await tester.enterText(
      find.byKey(const Key('auth-email')),
      'lifter@test.dev',
    );
    await tester.enterText(find.byKey(const Key('auth-password')), 'incorrect');
    await _tap(tester, 'SIGN IN');
    expect(find.text('Check your email and password.'), findsOneWidget);
    expect(repository.currentUser, isNull);
  });

  testWidgets(
    'signup waits for email confirmation without granting a session',
    (tester) async {
      final repository = _TestAuthRepository();
      addTearDown(repository.dispose);
      await _pump(tester, repository, createAccount: true);
      await tester.enterText(
        find.byKey(const Key('auth-email')),
        'lifter@test.dev',
      );
      await tester.enterText(
        find.byKey(const Key('auth-password')),
        'strong-pass',
      );
      await tester.enterText(
        find.byKey(const Key('auth-confirm-password')),
        'strong-pass',
      );
      await _tap(tester, 'CREATE ACCOUNT');

      expect(repository.signUpCalls, [('lifter@test.dev', 'strong-pass')]);
      expect(
        find.textContaining('Check your email to confirm'),
        findsOneWidget,
      );
      expect(find.text('SIGN IN'), findsOneWidget);
      expect(repository.currentUser, isNull);
    },
  );

  testWidgets('signup validates password strength and matching confirmation', (
    tester,
  ) async {
    final repository = _TestAuthRepository();
    addTearDown(repository.dispose);
    await _pump(tester, repository, createAccount: true);
    await tester.enterText(
      find.byKey(const Key('auth-email')),
      'lifter@test.dev',
    );
    await tester.enterText(find.byKey(const Key('auth-password')), 'short');
    await tester.enterText(
      find.byKey(const Key('auth-confirm-password')),
      'other',
    );
    await _tap(tester, 'CREATE ACCOUNT');
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(find.text('Your passwords do not match.'), findsOneWidget);
    expect(repository.signUpCalls, isEmpty);
  });

  testWidgets(
    'password reset sends email and shows an enumeration-safe notice',
    (tester) async {
      final repository = _TestAuthRepository();
      addTearDown(repository.dispose);
      await _pump(tester, repository);
      await tester.enterText(
        find.byKey(const Key('auth-email')),
        'lifter@test.dev',
      );
      await _tap(tester, 'Forgot password?');
      await _tap(tester, 'SEND RESET LINK');

      expect(repository.resetCalls, ['lifter@test.dev']);
      expect(
        find.textContaining('If this address has an account'),
        findsOneWidget,
      );
    },
  );

  testWidgets('recovery session accepts a new password through repository', (
    tester,
  ) async {
    final repository = _TestAuthRepository()..recovering = true;
    addTearDown(repository.dispose);
    await _pump(tester, repository);
    expect(find.text('CHOOSE A NEW PASSWORD'), findsOneWidget);
    expect(find.byKey(const Key('auth-email')), findsNothing);
    await tester.enterText(
      find.byKey(const Key('auth-password')),
      'new-strong-pass',
    );
    await tester.enterText(
      find.byKey(const Key('auth-confirm-password')),
      'new-strong-pass',
    );
    await _tap(tester, 'SAVE NEW PASSWORD');
    expect(repository.passwordUpdates, ['new-strong-pass']);
    expect(find.text('Your password has been updated.'), findsOneWidget);
  });

  testWidgets(
    'canceling password recovery signs out without changing the password',
    (tester) async {
      final repository = _TestAuthRepository()
        ..recovering = true
        ..user = const AuthUser(id: 'test-recovery-user');
      addTearDown(repository.dispose);
      await _pump(tester, repository);
      await _tap(tester, 'Cancel password reset');
      expect(repository.currentUser, isNull);
      expect(repository.isPasswordRecovery, isFalse);
      expect(repository.passwordUpdates, isEmpty);
      expect(find.text('CHOOSE A NEW PASSWORD'), findsNothing);
    },
  );

  testWidgets('Apple button is opt-in and does not simulate authentication', (
    tester,
  ) async {
    final repository = _TestAuthRepository();
    addTearDown(repository.dispose);
    await _pump(tester, repository, appleEnabled: true);
    await _tap(tester, 'Continue with Apple');
    expect(repository.appleCalls, 1);
    expect(repository.currentUser, isNull);
    expect(
      find.textContaining('Complete Apple sign-in in the browser'),
      findsOneWidget,
    );
  });

  testWidgets('pending submission disables repeated authentication requests', (
    tester,
  ) async {
    final gate = Completer<void>();
    final repository = _TestAuthRepository()..signInGate = gate;
    addTearDown(repository.dispose);
    await _pump(tester, repository);
    await tester.enterText(
      find.byKey(const Key('auth-email')),
      'lifter@test.dev',
    );
    await tester.enterText(
      find.byKey(const Key('auth-password')),
      'strong-pass',
    );
    await tester.ensureVisible(find.text('SIGN IN'));
    await tester.tap(find.text('SIGN IN'));
    await tester.pump();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(repository.signInCalls, hasLength(1));
    gate.complete();
    await tester.pumpAndSettle();
  });

  test('authUserProvider emits restored identity and later sign-out', () async {
    final repository = _TestAuthRepository()
      ..user = const AuthUser(id: 'user-a', email: 'lifter@test.dev');
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    addTearDown(repository.dispose);
    final observed = <AuthUser?>[];
    final subscription = container.listen(authUserProvider, (_, next) {
      if (next.hasValue) observed.add(next.value);
    });
    addTearDown(subscription.close);
    expect((await container.read(authUserProvider.future))?.id, 'user-a');
    await repository.signOut();
    await Future<void>.delayed(Duration.zero);
    expect(observed.first?.id, 'user-a');
    expect(observed.last, isNull);
  });
}

Future<void> _pump(
  WidgetTester tester,
  _TestAuthRepository repository, {
  bool createAccount = false,
  bool appleEnabled = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        authAppleEnabledProvider.overrideWithValue(appleEnabled),
      ],
      child: MaterialApp(
        theme: AppTheme.dark,
        home: AccountAccessScreen(createAccount: createAccount),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// Explicit fixture used only by tests; production defaults to unconfigured.
class _TestAuthRepository implements AuthRepository {
  final _changes = StreamController<AuthUser?>.broadcast();
  final signInCalls = <(String, String)>[];
  final signUpCalls = <(String, String)>[];
  final resetCalls = <String>[];
  final passwordUpdates = <String>[];
  AuthUser? user;
  AuthFailure? failure;
  bool recovering = false;
  int appleCalls = 0;
  Completer<void>? signInGate;

  @override
  bool get isConfigured => true;

  @override
  AuthUser? get currentUser => user;

  @override
  Stream<AuthUser?> get authStateChanges => _changes.stream;

  @override
  bool get isPasswordRecovery => recovering;

  @override
  Future<void> signIn(String email, String password) async {
    signInCalls.add((email, password));
    if (failure case final failure?) throw failure;
    if (signInGate case final gate?) await gate.future;
  }

  @override
  Future<bool> signUp(String email, String password) async {
    signUpCalls.add((email, password));
    return false;
  }

  @override
  Future<void> sendPasswordReset(String email) async => resetCalls.add(email);

  @override
  Future<void> updatePassword(String password) async {
    passwordUpdates.add(password);
    recovering = false;
  }

  @override
  Future<void> signOut() async {
    user = null;
    recovering = false;
    _changes.add(null);
  }

  @override
  Future<void> signInWithApple() async => appleCalls++;

  Future<void> dispose() => _changes.close();
}
