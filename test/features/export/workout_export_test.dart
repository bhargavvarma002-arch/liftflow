import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/export/domain/workout_export.dart';

void main() {
  test('CSV includes sessions and sets and protects spreadsheet users', () {
    final payload = <String, dynamic>{
      'workouts': [
        {
          'id': 'session-a',
          'name': '=risky, "name"',
          'status': 'completed',
          'started_at': '2026-10-31T10:00:00Z',
          'notes': 'hello\nworld',
          'exercises': [
            {'id': 'exercise-a', 'name': 'Bench'},
          ],
          'sets': [
            {
              'session_exercise_id': 'exercise-a',
              'set_number': 1,
              'set_type': 'working',
              'reps': 8,
              'weight_kg': 80,
              'notes': '+formula',
            },
          ],
        },
        {
          'id': 'session-b',
          'name': 'Empty session',
          'status': 'abandoned',
          'exercises': [],
          'sets': [],
        },
      ],
    };
    final csv = encodeWorkoutCsv(payload);
    expect(csv, contains('"\'=risky, ""name"""'));
    expect(csv, contains('"\'+formula"'));
    expect(csv, contains('"Bench",1,"working",8,80'));
    expect(csv, contains('"session-b","Empty session","abandoned"'));
    expect(jsonDecode(encodeWorkoutJson(payload)), payload);
  });
}
