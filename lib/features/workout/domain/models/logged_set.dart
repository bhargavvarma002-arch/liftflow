class LoggedSet {
  const LoggedSet({
    required this.exerciseId,
    required this.setNumber,
    required this.reps,
    required this.weightKg,
    required this.completedAt,
  });

  final String exerciseId;
  final int setNumber;
  final int reps;
  final double weightKg;
  final DateTime completedAt;

  double get volumeKg => reps * weightKg;
}
