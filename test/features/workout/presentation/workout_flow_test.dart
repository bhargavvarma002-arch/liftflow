import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/app/liftflow_app.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_repository.dart';

import '../../../helpers/fake_workout_session_repository.dart';

void main() {
  testWidgets('completes the three-screen workout flow', (tester) async {
    await _pumpWorkoutApp(tester);
    await tester.pumpAndSettle();

    expect(find.text("Today's Workout"), findsOneWidget);
    expect(find.text('Start Workout'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Start Workout'));
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Complete Set'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Complete Set'));
    await tester.pumpAndSettle();

    expect(find.text('Workout Complete'), findsOneWidget);
    expect(find.text('Strong work.'), findsOneWidget);
    expect(find.text('480 kg'), findsWidgets);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Undo last set'));
    await tester.pumpAndSettle();

    expect(find.text('Complete Set'), findsOneWidget);

    await tester.tap(find.text('Complete Set'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text("Today's Workout"), findsOneWidget);
    expect(find.text('Start Workout'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('today screen fits a compact mobile viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpWorkoutApp(tester);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Start Workout'), findsOneWidget);

    await tester.tap(find.text('Start Workout'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Complete Set'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Workout Complete'), findsOneWidget);
  });
}

Future<void> _pumpWorkoutApp(WidgetTester tester) {
  final sessionRepository = FakeWorkoutSessionRepository(
    now: () => DateTime(2026, 10, 17, 9),
  );
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environment: AppEnvironment.development,
            enableFoundationPreview: true,
          ),
        ),
        workoutRepositoryProvider.overrideWithValue(_SingleSetRepository()),
        workoutSessionRepositoryProvider.overrideWithValue(sessionRepository),
      ],
      child: const LiftFlowApp(),
    ),
  );
}

class _SingleSetRepository implements WorkoutRepository {
  @override
  Future<WorkoutPlan> getTodayWorkout() async {
    return WorkoutPlan(
      id: '00000000-0000-7000-8000-000000008002',
      planId: '00000000-0000-7000-8000-000000008001',
      version: 1,
      name: 'Test Workout',
      focus: 'Test focus',
      scheduledDate: DateTime(2026, 10, 17),
      estimatedDuration: const Duration(minutes: 20),
      exercises: const [
        ExercisePrescription(
          id: '00000000-0000-7000-8000-000000008101',
          prescriptionId: '00000000-0000-7000-8000-000000008201',
          name: 'Bench Press',
          targetSets: 1,
          targetReps: 8,
          targetWeightKg: 60,
          restDuration: Duration(seconds: 90),
          progressionIncrementKg: 2.5,
        ),
      ],
    );
  }
}
