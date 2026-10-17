class ExerciseSummary {
  const ExerciseSummary({
    required this.exerciseId,
    required this.name,
    required this.completedSets,
    required this.plannedSets,
    required this.volumeKg,
  });

  final String exerciseId;
  final String name;
  final int completedSets;
  final int plannedSets;
  final double volumeKg;
}

class NextExercisePreview {
  const NextExercisePreview({
    required this.exerciseId,
    required this.name,
    required this.currentWeightKg,
    required this.nextWeightKg,
    required this.explanation,
  });

  final String exerciseId;
  final String name;
  final double currentWeightKg;
  final double nextWeightKg;
  final String explanation;
}

class WorkoutSummary {
  const WorkoutSummary({
    required this.workoutName,
    required this.duration,
    required this.totalVolumeKg,
    required this.completedSetCount,
    required this.totalSetCount,
    required this.exercises,
    required this.nextWorkout,
  });

  final String workoutName;
  final Duration duration;
  final double totalVolumeKg;
  final int completedSetCount;
  final int totalSetCount;
  final List<ExerciseSummary> exercises;
  final List<NextExercisePreview> nextWorkout;

  double get completionRate => completedSetCount / totalSetCount;
}
