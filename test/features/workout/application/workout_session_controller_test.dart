import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/workout/application/workout_session_controller.dart';
import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/services/workout_summary_calculator.dart';

import '../../../helpers/fake_workout_session_repository.dart';

void main() {
  late DateTime now;
  late FakeWorkoutSessionRepository repository;

  setUp(() {
    now = DateTime(2026, 10, 17, 9);
    repository = FakeWorkoutSessionRepository(now: () => now);
  });

  Future<WorkoutSessionController> createController({
    required int targetSets,
  }) async {
    final state = await repository.startSession(_plan(targetSets: targetSets));
    final controller = WorkoutSessionController(
      initialState: state,
      repository: repository,
      now: () => now,
      enableHaptics: false,
    );
    addTearDown(controller.dispose);
    return controller;
  }

  test(
    'disposing while a save is in flight does not notify a disposed controller',
    () async {
      repository.writeDelay = const Duration(milliseconds: 20);
      final state = await repository.startSession(_plan(targetSets: 2));
      final controller = WorkoutSessionController(
        initialState: state,
        repository: repository,
        now: () => now,
        enableHaptics: false,
      );
      final saving = controller.completeCurrentSet();
      controller.dispose();
      expect(await saving, isFalse);
      expect(repository.logCalls, 1);
    },
  );

  test('completes a prefilled set only after persistence succeeds', () async {
    final controller = await createController(targetSets: 2);

    expect(controller.state.currentWeightKg, 60);
    expect(controller.state.currentReps, 8);

    expect(await controller.completeCurrentSet(), isTrue);

    expect(controller.state.completedSets, hasLength(1));
    expect(controller.state.completedSets.single.weightKg, 60);
    expect(controller.state.completedSets.single.reps, 8);
    expect(controller.state.activeSetIndex, 1);
    expect(controller.remainingRest, const Duration(seconds: 90));
  });

  test(
    'logs persisted adjustments and undo restores editable values',
    () async {
      final controller = await createController(targetSets: 2);

      await controller.adjustWeight(2.5);
      await controller.adjustReps(-1);
      await controller.completeCurrentSet();

      expect(controller.state.completedSets.single.weightKg, 62.5);
      expect(controller.state.completedSets.single.reps, 7);

      await controller.undoLastSet();

      expect(controller.state.completedSets, isEmpty);
      expect(controller.state.activeSetIndex, 0);
      expect(controller.state.currentWeightKg, 62.5);
      expect(controller.state.currentReps, 7);
      expect(controller.canUndo, isFalse);
    },
  );

  test('finishing the plan produces volume and progression', () async {
    final controller = await createController(targetSets: 1);

    now = now.add(const Duration(minutes: 20));
    await controller.completeCurrentSet();
    final summary = const WorkoutSummaryCalculator().calculate(
      controller.state,
    );

    expect(controller.state.isCompleted, isTrue);
    expect(summary.totalVolumeKg, 480);
    expect(summary.completionRate, 1);
    expect(summary.duration, const Duration(minutes: 20));
    expect(summary.nextWorkout.single.nextWeightKg, 62.5);
  });

  test('rest deadline clears when refreshed after it expires', () async {
    final controller = await createController(targetSets: 2);

    await controller.completeCurrentSet();
    now = now.add(const Duration(seconds: 91));
    await controller.refreshRestTimer();

    expect(controller.remainingRest, Duration.zero);
    expect(controller.state.restEndsAt, isNull);
  });

  test('failed database write leaves the active set unchanged', () async {
    final controller = await createController(targetSets: 2);
    repository.failNextLog = true;

    expect(await controller.completeCurrentSet(), isFalse);

    expect(controller.state.completedSets, isEmpty);
    expect(controller.state.activeSetIndex, 0);
    expect(controller.errorMessage, isNotNull);
  });

  test('rapid taps cannot create duplicate logs', () async {
    repository.writeDelay = const Duration(milliseconds: 10);
    final controller = await createController(targetSets: 2);

    final first = controller.completeCurrentSet();
    final second = controller.completeCurrentSet();

    expect(await first, isTrue);
    expect(await second, isFalse);
    expect(repository.logCalls, 1);
    expect(controller.state.completedSets, hasLength(1));
  });

  test('repeats actual weight when completed below target load', () async {
    final controller = await createController(targetSets: 1);

    await controller.adjustWeight(-2.5);
    await controller.completeCurrentSet();
    final summary = const WorkoutSummaryCalculator().calculate(
      controller.state,
    );

    expect(summary.nextWorkout.single.nextWeightKg, 57.5);
    expect(
      summary.nextWorkout.single.explanation,
      'Repeat this weight and build consistency.',
    );
  });
}

WorkoutPlan _plan({required int targetSets}) {
  return WorkoutPlan(
    id: '00000000-0000-7000-8000-000000008002',
    planId: '00000000-0000-7000-8000-000000008001',
    version: 1,
    name: 'Test Workout',
    focus: 'Test focus',
    scheduledDate: DateTime(2026, 10, 17),
    estimatedDuration: const Duration(minutes: 20),
    exercises: [
      ExercisePrescription(
        id: '00000000-0000-7000-8000-000000008101',
        prescriptionId: '00000000-0000-7000-8000-000000008201',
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
