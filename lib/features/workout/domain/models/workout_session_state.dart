import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';

enum WorkoutSessionStatus { active, completed }

class WorkoutSessionState {
  const WorkoutSessionState({
    required this.sessionId,
    required this.plan,
    required this.startedAt,
    required this.activeExerciseIndex,
    required this.activeSetIndex,
    required this.currentWeightKg,
    required this.currentReps,
    required this.completedSets,
    required this.status,
    this.restEndsAt,
    this.completedDuration,
  });

  factory WorkoutSessionState.initial({
    required String sessionId,
    required WorkoutPlan plan,
    required DateTime startedAt,
  }) {
    final firstExercise = plan.exercises.first;
    return WorkoutSessionState(
      sessionId: sessionId,
      plan: plan,
      startedAt: startedAt,
      activeExerciseIndex: 0,
      activeSetIndex: 0,
      currentWeightKg: firstExercise.targetWeightKg,
      currentReps: firstExercise.targetReps,
      completedSets: const [],
      status: WorkoutSessionStatus.active,
    );
  }

  final String sessionId;
  final WorkoutPlan plan;
  final DateTime startedAt;
  final int activeExerciseIndex;
  final int activeSetIndex;
  final double currentWeightKg;
  final int currentReps;
  final List<LoggedSet> completedSets;
  final WorkoutSessionStatus status;
  final DateTime? restEndsAt;
  final Duration? completedDuration;

  ExercisePrescription get activeExercise =>
      plan.exercises[activeExerciseIndex];

  bool get isCompleted => status == WorkoutSessionStatus.completed;

  double get progress => completedSets.length / plan.totalSets;

  Duration remainingRest(DateTime now) {
    final end = restEndsAt;
    if (end == null || !end.isAfter(now)) {
      return Duration.zero;
    }
    return end.difference(now);
  }

  LoggedSet? loggedSetFor(String exerciseId, int setNumber) {
    for (final loggedSet in completedSets) {
      if (loggedSet.exerciseId == exerciseId &&
          loggedSet.setNumber == setNumber) {
        return loggedSet;
      }
    }
    return null;
  }
}
