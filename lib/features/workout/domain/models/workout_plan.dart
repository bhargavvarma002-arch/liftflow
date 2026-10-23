import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';

class WorkoutPlan {
  const WorkoutPlan({
    required this.id,
    required this.planId,
    required this.version,
    required this.name,
    required this.focus,
    required this.scheduledDate,
    required this.estimatedDuration,
    required this.exercises,
  });

  /// Immutable plan-version UUID.
  final String id;

  /// Stable root plan UUID shared by all versions.
  final String planId;
  final int version;
  final String name;
  final String focus;
  final DateTime scheduledDate;
  final Duration estimatedDuration;
  final List<ExercisePrescription> exercises;

  int get totalSets =>
      exercises.fold(0, (total, exercise) => total + exercise.targetSets);
}
