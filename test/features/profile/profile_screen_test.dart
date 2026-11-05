import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/onboarding/data/onboarding_repository.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/features/profile/presentation/profile_screen.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';

void main() {
  for (final profilePending in [true, false]) {
    testWidgets(
      profilePending
          ? 'sign out warns of unsynced profile and respects cancel'
          : 'sign out warns of conflicted operations even when they are not retryable',
      (tester) async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final auth = _Auth();
        final store = DriftWorkoutStore(
          database: db,
          userId: 'account-a',
          seedDevelopmentFixture: false,
        );
        if (!profilePending) {
          await store.documents!.put('settings', 'preferences', {
            'haptics': true,
          });
          await db.customStatement(
            "UPDATE sync_outbox_entries SET status = 'conflict' WHERE user_id = ?",
            ['account-a'],
          );
        }
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(auth),
              onboardingControllerProvider.overrideWith(
                () => _Onboarding(profilePending: profilePending),
              ),
              driftWorkoutStoreProvider.overrideWithValue(store),
            ],
            child: MaterialApp(
              theme: AppTheme.dark,
              home: const ProfileScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Sign out'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sign out'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Some changes are not synced'),
          findsOneWidget,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(auth.signOutCalls, 0);
        await tester.tap(find.text('Sign out'));
        await tester.pumpAndSettle();
        auth.user = const AuthUser(id: 'account-b');
        await tester.tap(find.text('Sign out').last);
        await tester.pumpAndSettle();
        expect(auth.signOutCalls, 0);
        expect(
          find.text('Your account changed. Please try again.'),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        auth.user = const AuthUser(id: 'account-a');
        await tester.tap(find.text('Sign out'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sign out').last);
        await tester.pumpAndSettle();
        expect(auth.signOutCalls, 1);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      },
    );
  }
}

class _Onboarding extends OnboardingController {
  _Onboarding({required this.profilePending});
  final bool profilePending;
  @override
  Future<OnboardingState> build() async => OnboardingState(
    record: OnboardingRecord(
      draft: OnboardingDraft(goal: 'strength', equipment: 'full_gym'),
      localRevision: profilePending ? 1 : 0,
    ),
  );
}

class _Auth extends UnconfiguredAuthRepository {
  AuthUser user = const AuthUser(id: 'account-a');
  @override
  AuthUser? get currentUser => user;
  int signOutCalls = 0;
  @override
  bool get isConfigured => true;
  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}
