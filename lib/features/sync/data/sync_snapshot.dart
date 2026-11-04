import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';

class SnapshotReader {
  const SnapshotReader(this.json);
  final Map<String, dynamic> json;
  static final uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  String text(String key, {String? fallback, int max = 200}) {
    final value = json[key] ?? fallback;
    if (value is! String || value.length > max) {
      throw const FormatException('Invalid snapshot text.');
    }
    return value;
  }

  String id(String key) {
    final value = text(key);
    if (!uuid.hasMatch(value)) {
      throw const FormatException('Invalid snapshot identity.');
    }
    return value;
  }

  num number(String key, {num? fallback, num min = 0, num max = 1000000}) {
    final value = json[key] ?? fallback;
    if (value is! num || !value.isFinite || value < min || value > max) {
      throw const FormatException('Invalid snapshot value.');
    }
    return value;
  }

  int integer(String key, {int? fallback, int min = 0, int max = 1000000}) {
    final value = number(key, fallback: fallback, min: min, max: max);
    if (value != value.toInt()) {
      throw const FormatException('Invalid snapshot integer.');
    }
    return value.toInt();
  }

  bool flag(String key, {bool fallback = false}) {
    final value = json[key] ?? fallback;
    if (value is! bool) throw const FormatException('Invalid snapshot flag.');
    return value;
  }

  DateTime date(String key) => DateTime.parse(text(key));
  DateTime? optionalDate(String key) => json[key] == null ? null : date(key);
  List<SnapshotReader> rows(String key, {int max = 2000}) {
    final value = json[key];
    if (value is! List || value.length > max) {
      throw const FormatException('Invalid snapshot collection.');
    }
    return [
      for (final row in value)
        SnapshotReader(Map<String, dynamic>.from(row as Map)),
    ];
  }

  ExercisePrescription exercise() => ExercisePrescription(
    id: id('exercise_id'),
    prescriptionId: id('id'),
    name: text('name'),
    targetSets: integer('target_sets', min: 1, max: 30),
    targetReps: integer('target_reps', max: 999),
    targetWeightKg: number('target_weight_kg', max: 1500).toDouble(),
    restDuration: Duration(seconds: integer('rest_seconds', max: 3600)),
    progressionIncrementKg: number(
      'increment_kg',
      fallback: 0,
      max: 100,
    ).toDouble(),
    isExternalLoad: flag('external_load', fallback: true),
  );
  WorkoutPlan plan() => WorkoutPlan(
    id: id('id'),
    planId: id('plan_id'),
    version: integer('version', min: 1),
    name: text('name'),
    focus: text('focus', fallback: ''),
    scheduledDate: date('scheduled_date'),
    estimatedDuration: Duration(
      seconds: integer('estimated_seconds', max: 86400),
    ),
    exercises: [for (final row in rows('exercises', max: 60)) row.exercise()],
  );
}
