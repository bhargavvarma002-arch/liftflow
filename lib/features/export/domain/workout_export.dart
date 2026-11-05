import 'dart:convert';

/// Export values originate from persisted local snapshots, not demo content.
String encodeWorkoutJson(Map<String, dynamic> payload) =>
    const JsonEncoder.withIndent('  ').convert(payload);

/// CSV includes one row per set, plus a row for any session without sets.
/// User text is quoted and spreadsheet formula prefixes are neutralized.
String encodeWorkoutCsv(Map<String, dynamic> payload) {
  const header = [
    'session_id',
    'workout',
    'status',
    'started_at',
    'completed_at',
    'exercise',
    'set_number',
    'set_type',
    'reps',
    'weight_kg',
    'set_completed_at',
    'set_deleted_at',
    'notes',
  ];
  final rows = <List<Object?>>[header];
  for (final raw in (payload['workouts'] as List? ?? const [])) {
    final workout = Map<String, dynamic>.from(raw as Map);
    final names = <String, String>{};
    for (final rawExercise in (workout['exercises'] as List? ?? const [])) {
      final exercise = Map<String, dynamic>.from(rawExercise as Map);
      names[exercise['id'] as String] = exercise['name'] as String? ?? '';
    }
    final sets = workout['sets'] as List? ?? const [];
    if (sets.isEmpty) {
      rows.add([
        workout['id'],
        workout['name'],
        workout['status'],
        workout['started_at'],
        workout['completed_at'],
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        workout['notes'],
      ]);
    }
    for (final rawSet in sets) {
      final set = Map<String, dynamic>.from(rawSet as Map);
      rows.add([
        workout['id'],
        workout['name'],
        workout['status'],
        workout['started_at'],
        workout['completed_at'],
        names[set['session_exercise_id']],
        set['set_number'],
        set['set_type'],
        set['reps'],
        set['weight_kg'],
        set['completed_at'],
        set['deleted_at'],
        set['notes'],
      ]);
    }
  }
  return '${rows.map((row) => row.map(_csvValue).join(',')).join('\r\n')}\r\n';
}

String _csvValue(Object? value) {
  if (value == null) return '';
  if (value is num || value is bool) return value.toString();
  var text = value.toString();
  if (RegExp(r'^[\s]*[=+\-@]').hasMatch(text) ||
      text.startsWith('\t') ||
      text.startsWith('\r')) {
    text = "'$text";
  }
  return '"${text.replaceAll('"', '""')}"';
}
