import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';

abstract interface class WorkoutSessionRepository {
  Future<WorkoutSessionState?> recoverActiveSession();

  Future<WorkoutSessionState> startSession(WorkoutPlan plan);

  Future<WorkoutSessionState> updateDraft({
    required WorkoutSessionState state,
    required double weightKg,
    required int reps,
  });

  Future<WorkoutSessionState> logCurrentSet({
    required WorkoutSessionState state,
    WorkoutSetType setType = WorkoutSetType.working,
    double? rpe,
  });

  Future<WorkoutSessionState> clearRest(WorkoutSessionState state);

  Future<WorkoutSessionState> undoLastSet(WorkoutSessionState state);
}
