import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/exercises/application/exercise_catalog_provider.dart';
import 'package:liftflow/features/exercises/data/curated_exercises.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/onboarding/data/onboarding_repository.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/features/plans/presentation/plans_screen.dart';
import 'package:liftflow/features/premium/application/premium_controller.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';

void main() {
  for (final entitled in [false, true]) {
    testWidgets(
      entitled
          ? 'verified user saves the complete plan atomically'
          : 'free user can preview but cannot save a premium plan',
      (tester) async {
        final database = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(database.close);
        final store = DriftWorkoutStore(
          database: database,
          userId: 'account-a',
          seedDevelopmentFixture: false,
        );
        final auth = _Auth();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(database),
              authRepositoryProvider.overrideWithValue(auth),
              authUserProvider.overrideWith(
                (ref) => Stream.value(auth.currentUser),
              ),
              onboardingControllerProvider.overrideWith(_Profile.new),
              exerciseCatalogProvider.overrideWith(
                (ref) => Stream.value(curatedExercises),
              ),
              premiumAccessProvider.overrideWithValue(entitled),
              driftWorkoutStoreProvider.overrideWithValue(store),
            ],
            child: MaterialApp(theme: AppTheme.dark, home: const PlansScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Your plan preview'), findsOneWidget);
        expect(
          find.textContaining(
            'written preferences and limitations are not applied',
          ),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.text('Save plan'),
          600,
          scrollable: find.byType(Scrollable).first,
        );
        final button = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Save plan'),
        );
        if (!entitled) {
          expect(button.onPressed, isNull);
          expect(await store.listPlans(), isEmpty);
          expect(find.text('Explore premium'), findsOneWidget);
        } else {
          expect(button.onPressed, isNotNull);
          await tester.tap(find.text('Save plan'));
          await tester.pumpAndSettle();
          expect(await store.listPlans(), hasLength(12));
          final pending = await store.pendingOperations();
          expect(
            pending.where((operation) => operation.entityType == 'plan'),
            hasLength(12),
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 50));
      },
    );
  }
  testWidgets('plan save rolls back every day if one insert fails', (
    tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    await database.customSelect('SELECT 1').getSingle();
    await database.customStatement(
      "CREATE TRIGGER reject_second_plan BEFORE INSERT ON workout_plan_versions WHEN (SELECT COUNT(*) FROM workout_plan_versions) >= 1 BEGIN SELECT RAISE(ABORT, 'test failure'); END",
    );
    final store = DriftWorkoutStore(
      database: database,
      userId: 'account-a',
      seedDevelopmentFixture: false,
    );
    final auth = _Auth();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          authRepositoryProvider.overrideWithValue(auth),
          authUserProvider.overrideWith(
            (ref) => Stream.value(auth.currentUser),
          ),
          onboardingControllerProvider.overrideWith(_Profile.new),
          exerciseCatalogProvider.overrideWith(
            (ref) => Stream.value(curatedExercises),
          ),
          premiumAccessProvider.overrideWithValue(true),
          driftWorkoutStoreProvider.overrideWithValue(store),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: const PlansScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Save plan'),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save plan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not save the plan'), findsOneWidget);
    expect(await store.listPlans(), isEmpty);
    expect(await store.pendingOperations(), isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });
}

class _Auth extends UnconfiguredAuthRepository {
  @override
  AuthUser? get currentUser => const AuthUser(id: 'account-a');
  @override
  bool get isConfigured => true;
}

class _Profile extends OnboardingController {
  @override
  Future<OnboardingState> build() async => OnboardingState(
    record: OnboardingRecord(
      draft: OnboardingDraft(
        goal: 'strength',
        experience: 'beginner',
        equipment: 'full_gym',
        trainingDays: 3,
        sessionMinutes: 45,
        constraints: 'Avoid squats',
      ),
      completedAt: DateTime.utc(2026, 10, 1),
    ),
  );
}
