import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';
import 'package:liftflow/features/workout/domain/services/workout_summary_calculator.dart';

void main() {
  test('progression uses logged loads and excludes bodyweight from volume', () {
    const loaded = ExercisePrescription(
      id: 'loaded',
      name: 'Press',
      targetSets: 1,
      targetReps: 8,
      targetWeightKg: 0,
      restDuration: Duration(seconds: 90),
      progressionIncrementKg: 2.5,
    );
    const body = ExercisePrescription(
      id: 'body',
      name: 'Push-up',
      targetSets: 1,
      targetReps: 8,
      targetWeightKg: 0,
      restDuration: Duration(seconds: 90),
      progressionIncrementKg: 2.5,
      isExternalLoad: false,
    );
    final now = DateTime.utc(2026, 10, 31);
    LoggedSet logged(String id, double kg) => LoggedSet(
      id: 'set-$id',
      sessionExerciseId: 'session-$id',
      exerciseId: id,
      setNumber: 1,
      setType: WorkoutSetType.working,
      targetReps: 8,
      targetWeightKg: 0,
      reps: 8,
      weightKg: kg,
      completedAt: now,
    );
    final plan = WorkoutPlan(
      id: 'plan',
      planId: 'root',
      version: 1,
      name: 'Workout',
      focus: '',
      scheduledDate: now,
      estimatedDuration: const Duration(minutes: 30),
      exercises: const [loaded, body],
    );
    final state = WorkoutSessionState(
      sessionId: 'session',
      plan: plan,
      startedAt: now,
      activeExerciseIndex: 0,
      activeSetIndex: 0,
      currentWeightKg: 20,
      currentReps: 8,
      completedSets: [logged('loaded', 20), logged('body', 100)],
      status: WorkoutSessionStatus.completed,
    );
    final summary = const WorkoutSummaryCalculator().calculate(state);
    expect(summary.totalVolumeKg, 160);
    expect(summary.exercises.last.volumeKg, 0);
    expect(summary.nextWorkout, hasLength(1));
    expect(summary.nextWorkout.single.currentWeightKg, 20);
    expect(summary.nextWorkout.single.nextWeightKg, 22.5);
  });
  test('no working load means no invented weight progression', () {
    const exercise = ExercisePrescription(
      id: 'x',
      name: 'Press',
      targetSets: 1,
      targetReps: 8,
      targetWeightKg: 0,
      restDuration: Duration(seconds: 90),
      progressionIncrementKg: 2.5,
    );
    final now = DateTime.utc(2026, 10, 31);
    final plan = WorkoutPlan(
      id: 'plan',
      planId: 'root',
      version: 1,
      name: 'Workout',
      focus: '',
      scheduledDate: now,
      estimatedDuration: Duration.zero,
      exercises: const [exercise],
    );
    final set = LoggedSet(
      id: 'set',
      sessionExerciseId: 'exercise',
      exerciseId: 'x',
      setNumber: 1,
      setType: WorkoutSetType.working,
      targetReps: 8,
      targetWeightKg: 0,
      reps: 8,
      weightKg: 0,
      completedAt: now,
    );
    final state = WorkoutSessionState(
      sessionId: 'session',
      plan: plan,
      startedAt: now,
      activeExerciseIndex: 0,
      activeSetIndex: 0,
      currentWeightKg: 0,
      currentReps: 8,
      completedSets: [set],
      status: WorkoutSessionStatus.completed,
    );
    expect(
      const WorkoutSummaryCalculator().calculate(state).nextWorkout,
      isEmpty,
    );
  });
}
