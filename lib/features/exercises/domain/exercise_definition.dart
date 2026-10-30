import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';

enum ExerciseTracking { weighted, bodyweight, assisted, duration }

/// Catalog identity is independent of its user-facing name. Never change an id
/// when correcting instructions or renaming a movement.
class ExerciseDefinition {
  const ExerciseDefinition({
    required this.id,
    required this.name,
    required this.primaryMuscle,
    required this.equipment,
    required this.pattern,
    required this.instructions,
    this.aliases = const [],
    this.secondaryMuscles = const [],
    this.difficulty = 'beginner',
    this.unilateral = false,
    this.tracking = ExerciseTracking.weighted,
    this.substitutes = const [],
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String primaryMuscle;
  final List<String> secondaryMuscles;
  final Set<String> equipment;
  final String pattern;
  final List<String> instructions;
  final List<String> aliases;
  final String difficulty;
  final bool unilateral;
  final ExerciseTracking tracking;
  final List<String> substitutes;
  final bool isCustom;

  bool get usesExternalLoad => tracking == ExerciseTracking.weighted;
  bool availableWith(Set<String> available) => equipment.every(
    (item) => item == 'bodyweight' || available.contains(item),
  );

  bool matches(String query) {
    final haystack = [
      name,
      ...aliases,
      primaryMuscle,
      ...secondaryMuscles,
      pattern,
    ].join(' ').toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), ' ');
    final terms = query
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .trim();
    return terms.split(RegExp(r'\s+')).every(haystack.contains);
  }

  ExercisePrescription toPrescription({
    int sets = 3,
    int reps = 8,
    double weightKg = 0,
    int restSeconds = 90,
  }) => ExercisePrescription(
    id: id,
    name: name,
    targetSets: sets,
    targetReps: reps,
    targetWeightKg: usesExternalLoad ? weightKg : 0,
    restDuration: Duration(seconds: restSeconds),
    progressionIncrementKg: equipment.contains('barbell') ? 2.5 : 1,
    isExternalLoad: usesExternalLoad,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'primary_muscle': primaryMuscle,
    'secondary_muscles': secondaryMuscles,
    'equipment': equipment.toList()..sort(),
    'pattern': pattern,
    'instructions': instructions,
    'aliases': aliases,
    'difficulty': difficulty,
    'unilateral': unilateral,
    'tracking': tracking.name,
    'substitutes': substitutes,
  };

  factory ExerciseDefinition.fromJson(
    Map<String, dynamic> value, {
    bool isCustom = false,
  }) {
    final name = value['name'] as String? ?? '';
    final instructions = (value['instructions'] as List? ?? const [])
        .cast<String>();
    if (name.trim().isEmpty || name.length > 100 || instructions.isEmpty) {
      throw const FormatException('Exercise needs a name and instructions.');
    }
    return ExerciseDefinition(
      id: value['id'] as String,
      name: name,
      primaryMuscle: value['primary_muscle'] as String? ?? 'full body',
      secondaryMuscles: (value['secondary_muscles'] as List? ?? const [])
          .cast<String>(),
      equipment: (value['equipment'] as List? ?? const ['bodyweight'])
          .cast<String>()
          .toSet(),
      pattern: value['pattern'] as String? ?? 'accessory',
      instructions: instructions,
      aliases: (value['aliases'] as List? ?? const []).cast<String>(),
      difficulty: value['difficulty'] as String? ?? 'beginner',
      unilateral: value['unilateral'] == true,
      tracking: ExerciseTracking.values.byName(
        value['tracking'] as String? ?? 'weighted',
      ),
      substitutes: (value['substitutes'] as List? ?? const []).cast<String>(),
      isCustom: isCustom,
    );
  }
}
