enum RecordType { weight, repetitions, estimatedOneRepMax }

class PersonalRecord {
  const PersonalRecord({required this.exerciseId, required this.exerciseName,
    required this.type, required this.value, required this.date,
    required this.sessionId, this.previousValue, this.weightKg});
  final String exerciseId;
  final String exerciseName;
  final RecordType type;
  final double value;
  final double? previousValue;
  final double? weightKg;
  final DateTime date;
  final String sessionId;
  bool get isFirst => previousValue == null;
  String get label => switch(type) {
    RecordType.weight => 'Heaviest working set',
    RecordType.repetitions => 'Most reps at this weight',
    RecordType.estimatedOneRepMax => 'Estimated 1RM',
  };
  String get unitLabel => type == RecordType.repetitions ? 'reps' : 'kg';
}
