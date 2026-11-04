class CoachSuggestion {
  const CoachSuggestion({
    required this.source,
    required this.explanation,
    this.exerciseId,
    this.sets,
    this.reps,
    this.unavailableReason,
  });
  final String source;
  final String explanation;
  final String? exerciseId;
  final int? sets;
  final int? reps;
  final String? unavailableReason;

  factory CoachSuggestion.fromJson(
    Map<String, dynamic> json,
    Set<String> allowed,
  ) {
    final source = json['source'];
    final raw = json['suggestion'];
    if ((source != 'ai' && source != 'rules') || raw is! Map) {
      throw const FormatException('Invalid guidance response.');
    }
    final data = Map<String, dynamic>.from(raw);
    final explanation = data['explanation'];
    final id = data['exercise_id'];
    final sets = data['sets'];
    final reps = data['reps'];
    if (data.keys.any(
          (key) =>
              !{'explanation', 'exercise_id', 'sets', 'reps'}.contains(key),
        ) ||
        explanation is! String ||
        explanation.trim().isEmpty ||
        explanation.length > 500 ||
        (id != null && (id is! String || !allowed.contains(id))) ||
        (sets != null && (sets is! int || sets < 1 || sets > 5)) ||
        (reps != null && (reps is! int || reps < 1 || reps > 30))) {
      throw const FormatException('Invalid guidance response.');
    }
    final reason = json['unavailable_reason'];
    return CoachSuggestion(
      source: source as String,
      explanation: explanation,
      exerciseId: id as String?,
      sets: sets as int?,
      reps: reps as int?,
      unavailableReason: reason is String && reason.length <= 500
          ? reason
          : null,
    );
  }

  static CoachSuggestion offline(String exerciseId) => CoachSuggestion(
    source: 'rules',
    exerciseId: exerciseId,
    explanation: 'Choose a manageable weight, record your sets, and use completed workouts to guide future changes.',
    unavailableReason: 'AI could not be reached. Showing rules-based guidance.',
  );
}
