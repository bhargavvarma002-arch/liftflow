import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/core/database/app_database.dart' hide WorkoutPlan;
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/history/presentation/history_screen.dart';
import 'package:liftflow/features/workout/data/development_workout_fixture.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_repository.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_session_repository.dart';
import 'package:liftflow/features/workout/presentation/screens/today_workout_screen.dart';

void main() {
  testWidgets('an open active workout hides old account data after switching', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final changes = StreamController<AuthUser?>.broadcast();
    addTearDown(db.close);
    addTearDown(changes.close);
    final oldStore = DriftWorkoutStore(
      database: db,
      userId: 'account-a',
      seedDevelopmentFixture: false,
    );
    final plan = buildDevelopmentWorkoutFixture(DateTime.now());
    await oldStore.startSession(plan);
    final auth = _Auth();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appConfigProvider.overrideWithValue(
            const AppConfig(
              environment: AppEnvironment.development,
              enableFoundationPreview: false,
            ),
          ),
          authRepositoryProvider.overrideWithValue(auth),
          authUserProvider.overrideWith((ref) => changes.stream),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Consumer(
            builder: (context, ref, _) => TodayWorkoutScreen(
              repository: ref.watch(workoutRepositoryProvider),
              sessionRepository: ref.watch(workoutSessionRepositoryProvider),
              accountId: ref.watch(authUserProvider).asData?.value?.id,
              allowQuickWorkout: true,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    changes.add(auth.user);
    await tester.pumpAndSettle();
    expect(find.text('Resume Workout'), findsOneWidget);
    await tester.tap(find.text('Resume Workout'));
    await tester.pumpAndSettle();
    expect(find.text('Barbell Bench Press'), findsOneWidget);
    auth.user = const AuthUser(id: 'account-b');
    changes.add(auth.user);
    await tester.pumpAndSettle();
    expect(find.text('Barbell Bench Press'), findsNothing);
    expect(
      find.text('Your account changed. Return to the app to continue.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
  });
  testWidgets('an open history detail hides old account data after switching', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final changes = StreamController<AuthUser?>.broadcast();
    addTearDown(db.close);
    addTearDown(changes.close);
    final store = DriftWorkoutStore(
      database: db,
      userId: 'account-a',
      seedDevelopmentFixture: false,
    );
    final session = await store.startSession(
      buildDevelopmentWorkoutFixture(DateTime.now()),
    );
    await store.finishSession(session);
    final auth = _Auth();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appConfigProvider.overrideWithValue(
            const AppConfig(
              environment: AppEnvironment.development,
              enableFoundationPreview: false,
            ),
          ),
          authRepositoryProvider.overrideWithValue(auth),
          authUserProvider.overrideWith((ref) => changes.stream),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: const HistoryScreen()),
      ),
    );
    await tester.pump();
    changes.add(auth.user);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upper Strength'));
    await tester.pumpAndSettle();
    expect(find.text('Barbell Bench Press'), findsOneWidget);
    auth.user = const AuthUser(id: 'account-b');
    changes.add(auth.user);
    await tester.pumpAndSettle();
    expect(find.text('Barbell Bench Press'), findsNothing);
    expect(
      find.text('Your account changed. Return to the app to continue.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
  });
  testWidgets(
    'a late recovery for an old account cannot replace the new workout',
    (tester) async {
      final original = buildDevelopmentWorkoutFixture(DateTime.now());
      WorkoutPlan named(String name) => WorkoutPlan(
        id: original.id,
        planId: original.planId,
        version: 1,
        name: name,
        focus: original.focus,
        scheduledDate: original.scheduledDate,
        estimatedDuration: original.estimatedDuration,
        exercises: original.exercises,
      );
      final a = _DelayedRepository(named('Old account workout'), delayed: true);
      final b = _DelayedRepository(named('New account workout'));
      Widget screen(_DelayedRepository repo) => MaterialApp(
        theme: AppTheme.dark,
        home: TodayWorkoutScreen(repository: repo, sessionRepository: repo),
      );
      await tester.pumpWidget(screen(a));
      await tester.pump();
      await tester.pumpWidget(screen(b));
      await tester.pumpAndSettle();
      expect(find.text('New account workout'), findsOneWidget);
      a.recovery.complete(
        WorkoutSessionState.initial(
          sessionId: 'old-session',
          plan: a.plan,
          startedAt: DateTime.now(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('New account workout'), findsOneWidget);
      expect(find.text('Old account workout'), findsNothing);
    },
  );
}

class _Auth extends UnconfiguredAuthRepository {
  AuthUser user = const AuthUser(id: 'account-a');
  @override
  AuthUser? get currentUser => user;
  @override
  bool get isConfigured => true;
}

class _DelayedRepository
    implements WorkoutRepository, WorkoutSessionRepository {
  _DelayedRepository(this.plan, {bool delayed = false}) {
    if (!delayed) recovery.complete(null);
  }
  final WorkoutPlan plan;
  final recovery = Completer<WorkoutSessionState?>();
  @override
  Future<WorkoutSessionState?> recoverActiveSession() => recovery.future;
  @override
  Future<WorkoutPlan> getTodayWorkout() async => plan;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
