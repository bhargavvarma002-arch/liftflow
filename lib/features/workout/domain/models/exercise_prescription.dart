class ExercisePrescription {
  const ExercisePrescription({
    required this.id,
    required this.name,
    required this.targetSets,
    required this.targetReps,
    required this.targetWeightKg,
    required this.restDuration,
    required this.progressionIncrementKg,
    this.prescriptionId,
    this.isExternalLoad = true,
  });

  /// Stable exercise-catalog UUID.
  final String id;

  /// Immutable plan/session prescription UUID when persisted.
  final String? prescriptionId;
  final String name;
  final int targetSets;
  final int targetReps;
  final double targetWeightKg;
  final Duration restDuration;
  final double progressionIncrementKg;
  final bool isExternalLoad;
}
