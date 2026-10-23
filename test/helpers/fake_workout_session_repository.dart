import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_session_repository.dart';

class FakeWorkoutSessionRepository implements WorkoutSessionRepository {
  FakeWorkoutSessionRepository({required this.now, this.writeDelay});

  DateTime Function() now;
  Duration? writeDelay;
  WorkoutSessionState? activeState;
  bool failNextLog = false;
  int logCalls = 0;

  @override
  Future<WorkoutSessionState?> recoverActiveSession() async => activeState;

  @override
  Future<WorkoutSessionState> startSession(WorkoutPlan plan) async {
    return activeState ??= WorkoutSessionState.initial(
      sessionId: '00000000-0000-7000-8000-000000009001',
      plan: plan,
      startedAt: now(),
    );
  }

  @override
  Future<WorkoutSessionState> updateDraft({
    required WorkoutSessionState state,
    required double weightKg,
    required int reps,
  }) async {
    return activeState = _copy(
      state,
      currentWeightKg: weightKg,
      currentReps: reps,
    );
  }

  @override
  Future<WorkoutSessionState> logCurrentSet({
    required WorkoutSessionState state,
    WorkoutSetType setType = WorkoutSetType.working,
    double? rpe,
  }) async {
    logCalls += 1;
    if (writeDelay case final delay?) {
      await Future<void>.delayed(delay);
    }
    if (failNextLog) {
      failNextLog = false;
      throw StateError('simulated write failure');
    }

    final exercise = state.activeExercise;
    final setNumber = state.activeSetIndex + 1;
    final alreadyLogged = state.completedSets.any(
      (set) =>
          set.exerciseId == exercise.id &&
          set.setNumber == setNumber &&
          set.setType == setType,
    );
    if (alreadyLogged) {
      return state;
    }
    final completedAt = now();
    final completedSets = [
      ...state.completedSets,
      LoggedSet(
        id: 'set-${state.completedSets.length + 1}',
        sessionExerciseId: exercise.prescriptionId ?? exercise.id,
        exerciseId: exercise.id,
        setNumber: setNumber,
        setType: setType,
        targetReps: exercise.targetReps,
        targetWeightKg: exercise.targetWeightKg,
        reps: state.currentReps,
        weightKg: state.currentWeightKg,
        rpe: rpe,
        completedAt: completedAt,
      ),
    ];
    final isComplete = completedSets.length == state.plan.totalSets;
    if (isComplete) {
      return activeState = WorkoutSessionState(
        sessionId: state.sessionId,
        plan: state.plan,
        startedAt: state.startedAt,
        activeExerciseIndex: state.activeExerciseIndex,
        activeSetIndex: state.activeSetIndex,
        currentWeightKg: state.currentWeightKg,
        currentReps: state.currentReps,
        completedSets: completedSets,
        status: WorkoutSessionStatus.completed,
        completedDuration: completedAt.difference(state.startedAt),
      );
    }

    var nextExerciseIndex = state.activeExerciseIndex;
    var nextSetIndex = state.activeSetIndex + 1;
    if (nextSetIndex >= exercise.targetSets) {
      nextExerciseIndex += 1;
      nextSetIndex = 0;
    }
    final nextExercise = state.plan.exercises[nextExerciseIndex];
    return activeState = WorkoutSessionState(
      sessionId: state.sessionId,
      plan: state.plan,
      startedAt: state.startedAt,
      activeExerciseIndex: nextExerciseIndex,
      activeSetIndex: nextSetIndex,
      currentWeightKg: nextExercise.targetWeightKg,
      currentReps: nextExercise.targetReps,
      completedSets: completedSets,
      status: WorkoutSessionStatus.active,
      restEndsAt: completedAt.add(exercise.restDuration),
    );
  }

  @override
  Future<WorkoutSessionState> clearRest(WorkoutSessionState state) async {
    return activeState = _copy(state, clearRest: true);
  }

  @override
  Future<WorkoutSessionState> undoLastSet(WorkoutSessionState state) async {
    if (state.completedSets.isEmpty) {
      return state;
    }
    final removed = state.completedSets.last;
    final exerciseIndex = state.plan.exercises.indexWhere(
      (exercise) => exercise.id == removed.exerciseId,
    );
    return activeState = WorkoutSessionState(
      sessionId: state.sessionId,
      plan: state.plan,
      startedAt: state.startedAt,
      activeExerciseIndex: exerciseIndex,
      activeSetIndex: removed.setNumber - 1,
      currentWeightKg: removed.weightKg,
      currentReps: removed.reps,
      completedSets: state.completedSets.sublist(
        0,
        state.completedSets.length - 1,
      ),
      status: WorkoutSessionStatus.active,
    );
  }

  WorkoutSessionState _copy(
    WorkoutSessionState state, {
    double? currentWeightKg,
    int? currentReps,
    bool clearRest = false,
  }) {
    return WorkoutSessionState(
      sessionId: state.sessionId,
      plan: state.plan,
      startedAt: state.startedAt,
      activeExerciseIndex: state.activeExerciseIndex,
      activeSetIndex: state.activeSetIndex,
      currentWeightKg: currentWeightKg ?? state.currentWeightKg,
      currentReps: currentReps ?? state.currentReps,
      completedSets: state.completedSets,
      status: state.status,
      restEndsAt: clearRest ? null : state.restEndsAt,
      completedDuration: state.completedDuration,
    );
  }
}
