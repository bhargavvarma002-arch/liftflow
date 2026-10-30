import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/exercises/data/curated_exercises.dart';
import 'package:liftflow/features/exercises/domain/exercise_definition.dart';

void main() {
  test(
    'catalog IDs and names are unique and exercises have usable metadata',
    () {
      expect(curatedExercises.length, greaterThanOrEqualTo(40));
      expect(
        curatedExercises.map((e) => e.id).toSet(),
        hasLength(curatedExercises.length),
      );
      expect(
        curatedExercises.map((e) => e.name.toLowerCase()).toSet(),
        hasLength(curatedExercises.length),
      );
      for (final exercise in curatedExercises) {
        expect(exercise.instructions, isNotEmpty);
        expect(exercise.equipment, isNotEmpty);
        expect(exercise.matches(exercise.name), isTrue);
      }
    },
  );

  test('equipment filtering and bodyweight tracking are distinct', () {
    final pushup = curatedExercises.singleWhere((e) => e.name == 'Push-up');
    final bench = curatedExercises.singleWhere(
      (e) => e.name == 'Barbell Bench Press',
    );
    expect(pushup.availableWith({}), isTrue);
    expect(pushup.tracking, ExerciseTracking.bodyweight);
    expect(bench.availableWith({}), isFalse);
    expect(bench.availableWith({'barbell'}), isTrue);
  });
}
