enum WorkoutSetType { warmUp, working }

class LoggedSet {
  const LoggedSet({
    required this.id,
    required this.sessionExerciseId,
    required this.exerciseId,
    required this.setNumber,
    required this.setType,
    required this.targetReps,
    required this.targetWeightKg,
    required this.reps,
    required this.weightKg,
    required this.completedAt,
    this.rpe,
  });

  final String id;
  final String sessionExerciseId;
  final String exerciseId;
  final int setNumber;
  final WorkoutSetType setType;
  final int targetReps;
  final double targetWeightKg;
  final int reps;
  final double weightKg;
  final double? rpe;
  final DateTime completedAt;

  double get volumeKg => reps * weightKg;

  bool get isWorkingSet => setType == WorkoutSetType.working;
}
