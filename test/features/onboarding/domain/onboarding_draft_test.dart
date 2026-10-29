import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';

OnboardingDraft _completeDraft() => OnboardingDraft(
  goal: 'strength',
  experience: 'beginner',
  age: 28,
  heightCm: 175,
  weightKg: 75,
  equipment: 'full_gym',
  trainingDays: 3,
  sessionMinutes: 45,
  constraints: 'Prefer dumbbell rows.',
  units: 'metric',
  step: 8,
  consent: true,
);

void main() {
  test('incomplete drafts round-trip without inventing answers', () {
    final draft = OnboardingDraft(step: 3);
    final restored = OnboardingDraft.fromJson(
      jsonDecode(jsonEncode(draft.toJson())) as Map<String, dynamic>,
    );

    expect(restored, draft);
    expect(restored.age, isNull);
    expect(restored.heightCm, isNull);
    expect(restored.goal, isNull);
    expect(restored.consent, isFalse);
    expect(restored.isComplete, isFalse);
  });

  test(
    'complete answers and canonical measurements survive JSON round-trip',
    () {
      final draft = _completeDraft().copyWith(
        units: 'imperial',
        equipment: 'custom',
        customEquipment: ['Adjustable dumbbells', 'Bench'],
      );
      final json = draft.toJson();

      expect(json['height_cm'], 175);
      expect(json['weight_kg'], 75);
      expect(json['session_minutes'], 45);
      expect(json['custom_equipment'], ['Adjustable dumbbells', 'Bench']);
      expect(OnboardingDraft.fromJson(json), draft);
      expect(draft.validate(), isEmpty);
    },
  );

  test('copyWith supports explicitly clearing nullable answers', () {
    final original = _completeDraft();
    final changed = original.copyWith(age: null, goal: null, heightCm: null);

    expect(changed.age, isNull);
    expect(changed.goal, isNull);
    expect(changed.heightCm, isNull);
    expect(changed.weightKg, 75);
    expect(original.age, 28);
  });

  test('equipment lists cannot mutate an existing draft', () {
    final equipment = ['Bench'];
    final draft = _completeDraft().copyWith(
      equipment: 'custom',
      customEquipment: equipment,
    );
    equipment.add('Barbell');

    expect(draft.customEquipment, ['Bench']);
    expect(() => draft.customEquipment.add('Dumbbell'), throwsUnsupportedError);
    (draft.toJson()['custom_equipment'] as List<String>).add('Rack');
    expect(draft.customEquipment, ['Bench']);
  });

  test('step validation only requires answers for the current question', () {
    final draft = OnboardingDraft(goal: 'strength');

    expect(draft.validateStep(0), isEmpty);
    expect(draft.validateStep(1).keys, ['experience']);
    expect(draft.validateStep(3).keys, ['height_cm', 'weight_kg']);
    expect(draft.validateStep(7), isEmpty);
    expect(draft.validateStep(8), contains('consent'));
    expect(draft.validateStep(9), contains('step'));
  });

  test('adult and measurement boundary values are accepted', () {
    expect(
      _completeDraft().copyWith(age: 18, heightCm: 80, weightKg: 20).validate(),
      isEmpty,
    );
    expect(
      _completeDraft()
          .copyWith(age: 120, heightCm: 250, weightKg: 400)
          .validate(),
      isEmpty,
    );
  });

  test(
    'invalid values remain in drafts and return friendly validation errors',
    () {
      final draft = _completeDraft().copyWith(
        age: 17,
        heightCm: 79,
        weightKg: 401,
      );

      expect(draft.age, 17);
      expect(draft.heightCm, 79);
      expect(draft.weightKg, 401);
      expect(
        draft.validate().keys,
        containsAll(['age', 'height_cm', 'weight_kg']),
      );
      expect(_completeDraft().copyWith(age: 121).validate(), contains('age'));
      expect(
        _completeDraft().copyWith(heightCm: double.nan).validate(),
        contains('height_cm'),
      );
      expect(
        _completeDraft().copyWith(weightKg: double.infinity).validate(),
        contains('weight_kg'),
      );
    },
  );

  test('goals, equipment, days and duration use the approved choices', () {
    expect(
      _completeDraft().copyWith(goal: 'unknown').validate(),
      contains('goal'),
    );
    expect(
      _completeDraft().copyWith(experience: 'expert').validate(),
      contains('experience'),
    );
    expect(
      _completeDraft().copyWith(equipment: 'custom').validate(),
      contains('custom_equipment'),
    );
    expect(
      _completeDraft().copyWith(trainingDays: 1).validate(),
      contains('training_days'),
    );
    expect(
      _completeDraft().copyWith(trainingDays: 7).validate(),
      contains('training_days'),
    );
    expect(
      _completeDraft().copyWith(sessionMinutes: 50).validate(),
      contains('session_minutes'),
    );
    expect(
      _completeDraft().copyWith(units: 'unknown').validate(),
      contains('units'),
    );
    for (final minutes in OnboardingDraft.durations) {
      expect(
        _completeDraft().copyWith(sessionMinutes: minutes).validate(),
        isEmpty,
      );
    }
  });

  test('custom equipment matches server item count and item length limits', () {
    final draft = _completeDraft().copyWith(equipment: 'custom');
    expect(
      draft.copyWith(customEquipment: ['a' * 100]).validate(),
      contains('custom_equipment'),
    );
    expect(
      draft.copyWith(customEquipment: List.filled(31, 'Bench')).validate(),
      contains('custom_equipment'),
    );
    expect(
      draft.copyWith(customEquipment: ['Bench', '  ']).validate(),
      contains('custom_equipment'),
    );
    expect(draft.copyWith(customEquipment: ['a' * 80]).validate(), isEmpty);
    expect(
      draft.copyWith(customEquipment: List.filled(30, 'Mat')).validate(),
      isEmpty,
    );
  });

  test(
    'optional free text has a 500-character limit and consent is required',
    () {
      expect(
        _completeDraft().copyWith(constraints: 'a' * 500).validate(),
        isEmpty,
      );
      expect(
        _completeDraft().copyWith(constraints: 'a' * 501).validate(),
        contains('constraints'),
      );
      expect(
        _completeDraft().copyWith(consent: false).validate(),
        contains('consent'),
      );
      expect(
        _completeDraft()
            .copyWith(consent: false)
            .validate(requireConsent: false),
        isEmpty,
      );
    },
  );

  test(
    'fractional JSON values cannot silently become valid integer answers',
    () {
      final json = _completeDraft().toJson()
        ..['age'] = 18.5
        ..['training_days'] = 3.5;

      final draft = OnboardingDraft.fromJson(json);
      expect(draft.validate().keys, containsAll(['age', 'training_days']));
    },
  );

  test('unit conversions preserve canonical measurements', () {
    expect(centimetersToInches(182.88), closeTo(72, 0.000001));
    expect(inchesToCentimeters(72), closeTo(182.88, 0.000001));
    expect(kilogramsToPounds(100), closeTo(220.46226218, 0.000001));
    expect(
      poundsToKilograms(kilogramsToPounds(83.75)),
      closeTo(83.75, 0.000001),
    );
    expect(
      inchesToCentimeters(centimetersToInches(177.5)),
      closeTo(177.5, 0.000001),
    );
  });
}
