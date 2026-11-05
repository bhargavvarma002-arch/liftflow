import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/ai/domain/coach_suggestion.dart';

void main() {
  const id = 'exercise-a';
  test('accepts structured AI output only for allowed exercises', () {
    final result = CoachSuggestion.fromJson(
      {
        'source': 'ai',
        'suggestion': {
          'explanation': 'Train with control.',
          'exercise_id': id,
          'sets': 3,
          'reps': 8,
        },
      },
      {id},
    );
    expect(result.source, 'ai');
    expect(result.exerciseId, id);
    expect(result.sets, 3);
    expect(
      () => CoachSuggestion.fromJson(
        {
          'source': 'ai',
          'suggestion': {'explanation': 'Try this.', 'exercise_id': 'other'},
        },
        {id},
      ),
      throwsFormatException,
    );
  });
  test('rejects unknown sources, loads and out-of-range values', () {
    for (final bad in [
      {
        'source': 'fake',
        'suggestion': {'explanation': 'Hi'},
      },
      {
        'source': 'ai',
        'suggestion': {'explanation': 'Hi', 'weight_kg': 100},
      },
      {
        'source': 'ai',
        'suggestion': {'explanation': 'Hi', 'sets': 9},
      },
    ]) {
      expect(() => CoachSuggestion.fromJson(bad, {id}), throwsFormatException);
    }
    expect(CoachSuggestion.offline(id).source, 'rules');
  });
}
