import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';

enum WorkoutSessionStatus { active, completed, abandoned }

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
    this.pausedAt,
    this.pausedDuration = Duration.zero,
    this.notes = '',
    this.skippedExerciseIds = const {},
    this.pausedRestSeconds,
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
  final DateTime? pausedAt;
  final Duration pausedDuration;
  final String notes;
  final Set<String> skippedExerciseIds;
  final int? pausedRestSeconds;
  bool get isPaused => pausedAt != null;
  Duration elapsed(DateTime now) => completedDuration ?? Duration(seconds: ((pausedAt ?? now).difference(startedAt).inSeconds - pausedDuration.inSeconds).clamp(0, 31536000));

  ExercisePrescription get activeExercise =>
      plan.exercises[activeExerciseIndex];

  bool get isCompleted => status == WorkoutSessionStatus.completed;

  double get progress => plan.totalSets == 0 ? 0 : (completedSets.length / plan.totalSets).clamp(0,1);

  Duration remainingRest(DateTime now) {
    if (pausedRestSeconds != null) return Duration(seconds: pausedRestSeconds!);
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
