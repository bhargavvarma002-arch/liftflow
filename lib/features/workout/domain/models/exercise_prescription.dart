class ExercisePrescription {
  const ExercisePrescription({
    required this.id,
    required this.name,
    required this.targetSets,
    required this.targetReps,
    required this.targetWeightKg,
    required this.restDuration,
    required this.progressionIncrementKg,
  });

  final String id;
  final String name;
  final int targetSets;
  final int targetReps;
  final double targetWeightKg;
  final Duration restDuration;
  final double progressionIncrementKg;
}
