import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/liftflow_app.dart';
import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_repository.dart';

void main() {
  testWidgets('completes the three-screen workout flow', (tester) async {
    await tester.pumpWidget(LiftFlowApp(repository: _SingleSetRepository()));

    expect(find.text("Today's Workout"), findsOneWidget);
    expect(find.text('Start Workout'), findsOneWidget);

    await tester.tap(find.text('Start Workout'));
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Complete Set'), findsOneWidget);

    await tester.tap(find.text('Complete Set'));
    await tester.pumpAndSettle();

    expect(find.text('Workout Complete'), findsOneWidget);
    expect(find.text('Strong work.'), findsOneWidget);
    expect(find.text('480 kg'), findsWidgets);

    await tester.tap(find.text('Undo last set'));
    await tester.pumpAndSettle();

    expect(find.text('Complete Set'), findsOneWidget);

    await tester.tap(find.text('Complete Set'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text("Today's Workout"), findsOneWidget);
    expect(find.text('Start Workout'), findsOneWidget);
  });

  testWidgets('today screen fits a compact mobile viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(LiftFlowApp(repository: _SingleSetRepository()));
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

class _SingleSetRepository implements WorkoutRepository {
  @override
  WorkoutPlan getTodayWorkout() {
    return WorkoutPlan(
      id: 'test-workout',
      name: 'Test Workout',
      focus: 'Test focus',
      scheduledDate: DateTime(2026, 10, 17),
      estimatedDuration: const Duration(minutes: 20),
      exercises: const [
        ExercisePrescription(
          id: 'bench-press',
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
