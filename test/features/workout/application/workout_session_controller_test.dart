import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/workout/application/workout_session_controller.dart';
import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/services/workout_summary_calculator.dart';

void main() {
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 10, 17, 9);
  });

  test('completes a prefilled set with one action', () {
    final controller = WorkoutSessionController(
      plan: _plan(targetSets: 2),
      now: () => now,
      enableHaptics: false,
    );
    addTearDown(controller.dispose);

    expect(controller.state.currentWeightKg, 60);
    expect(controller.state.currentReps, 8);

    controller.completeCurrentSet();

    expect(controller.state.completedSets, hasLength(1));
    expect(controller.state.completedSets.single.weightKg, 60);
    expect(controller.state.completedSets.single.reps, 8);
    expect(controller.state.activeSetIndex, 1);
    expect(controller.remainingRest, const Duration(seconds: 90));
  });

  test('logs adjustments and undo restores the editable set', () {
    final controller = WorkoutSessionController(
      plan: _plan(targetSets: 2),
      now: () => now,
      enableHaptics: false,
    );
    addTearDown(controller.dispose);

    controller.adjustWeight(2.5);
    controller.adjustReps(-1);
    controller.completeCurrentSet();

    expect(controller.state.completedSets.single.weightKg, 62.5);
    expect(controller.state.completedSets.single.reps, 7);

    controller.undoLastSet();

    expect(controller.state.completedSets, isEmpty);
    expect(controller.state.activeSetIndex, 0);
    expect(controller.state.currentWeightKg, 62.5);
    expect(controller.state.currentReps, 7);
    expect(controller.canUndo, isFalse);
  });

  test('finishing the plan produces volume and progression', () {
    final controller = WorkoutSessionController(
      plan: _plan(targetSets: 1),
      now: () => now,
      enableHaptics: false,
    );
    addTearDown(controller.dispose);

    now = now.add(const Duration(minutes: 20));
    controller.completeCurrentSet();
    final summary = const WorkoutSummaryCalculator().calculate(
      controller.state,
    );

    expect(controller.state.isCompleted, isTrue);
    expect(summary.totalVolumeKg, 480);
    expect(summary.completionRate, 1);
    expect(summary.duration, const Duration(minutes: 20));
    expect(summary.nextWorkout.single.nextWeightKg, 62.5);
  });

  test('rest deadline clears when refreshed after it expires', () {
    final controller = WorkoutSessionController(
      plan: _plan(targetSets: 2),
      now: () => now,
      enableHaptics: false,
    );
    addTearDown(controller.dispose);

    controller.completeCurrentSet();
    now = now.add(const Duration(seconds: 91));
    controller.refreshRestTimer();

    expect(controller.remainingRest, Duration.zero);
    expect(controller.state.restEndsAt, isNull);
  });

  test('repeats the target weight when completed below target load', () {
    final controller = WorkoutSessionController(
      plan: _plan(targetSets: 1),
      now: () => now,
      enableHaptics: false,
    );
    addTearDown(controller.dispose);

    controller.adjustWeight(-2.5);
    controller.completeCurrentSet();
    final summary = const WorkoutSummaryCalculator().calculate(
      controller.state,
    );

    expect(summary.nextWorkout.single.nextWeightKg, 60);
    expect(
      summary.nextWorkout.single.explanation,
      'Repeat this weight and build consistency.',
    );
  });
}

WorkoutPlan _plan({required int targetSets}) {
  return WorkoutPlan(
    id: 'test-workout',
    name: 'Test Workout',
    focus: 'Test focus',
    scheduledDate: DateTime(2026, 10, 17),
    estimatedDuration: const Duration(minutes: 20),
    exercises: [
      ExercisePrescription(
        id: 'bench-press',
        name: 'Bench Press',
        targetSets: targetSets,
        targetReps: 8,
        targetWeightKg: 60,
        restDuration: const Duration(seconds: 90),
        progressionIncrementKg: 2.5,
      ),
    ],
  );
}
