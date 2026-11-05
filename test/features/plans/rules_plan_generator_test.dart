import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/exercises/data/curated_exercises.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/features/plans/domain/rules_plan_generator.dart';

void main() {
  final generator = RulesPlanGenerator(curatedExercises);
  final start = DateTime(2026, 11, 2);
  for (final days in [2, 3, 4, 5, 6]) {
    for (final equipment in [
      'full_gym',
      'dumbbells',
      'barbell_rack',
      'bodyweight',
    ]) {
      test(
        '$days days with $equipment yields four weeks of constrained plans',
        () {
          final excluded = curatedExercises.first.id;
          final profile = OnboardingDraft(
            goal: 'strength',
            experience: 'beginner',
            equipment: equipment,
            trainingDays: days,
            sessionMinutes: 30,
            excludedExercises: [excluded],
          );
          final plans = generator.generate(
            accountId: 'account-a',
            profile: profile,
            startDate: start,
          );
          final repeat = generator.generate(
            accountId: 'account-a',
            profile: profile,
            startDate: start,
          );
          expect(plans, hasLength(days * 4));
          expect(
            plans.map((p) => p.id).toList(),
            repeat.map((p) => p.id).toList(),
          );
          expect(plans.map((p) => p.id).toSet(), hasLength(days * 4));
          for (final plan in plans) {
            expect(plan.exercises.length, greaterThanOrEqualTo(2));
            expect(plan.estimatedDuration.inMinutes, lessThanOrEqualTo(30));
            expect(
              plan.exercises.map((e) => e.id).toSet(),
              hasLength(plan.exercises.length),
            );
            for (final e in plan.exercises) {
              expect(e.id, isNot(excluded));
              expect(e.targetWeightKg, 0);
              final source = curatedExercises.singleWhere(
                (item) => item.id == e.id,
              );
              final available = switch (equipment) {
                'bodyweight' => <String>{'bodyweight'},
                'dumbbells' => <String>{'bodyweight', 'dumbbell'},
                'barbell_rack' => <String>{'bodyweight', 'barbell'},
                _ => <String>{
                  'bodyweight',
                  'barbell',
                  'dumbbell',
                  'kettlebell',
                  'pullup_bar',
                  'machine',
                  'cable',
                },
              };
              expect(source.availableWith(available), isTrue);
            }
          }
        },
      );
    }
  }
  test('incompatible exclusions fail instead of inventing exercises', () {
    final profile = OnboardingDraft(
      goal: 'strength',
      experience: 'beginner',
      equipment: 'bodyweight',
      trainingDays: 3,
      sessionMinutes: 30,
      excludedExercises: curatedExercises.map((e) => e.id).toList(),
    );
    expect(
      () => generator.generate(
        accountId: 'account-a',
        profile: profile,
        startDate: start,
      ),
      throwsA(isA<PlanGenerationFailure>()),
    );
  });
  test('plans are scoped to the account and honor chosen weekdays', () {
    final profile = OnboardingDraft(
      goal: 'strength',
      experience: 'intermediate',
      equipment: 'full_gym',
      trainingDays: 2,
      preferredDays: [2, 6],
      sessionMinutes: 45,
    );
    final a = generator.generate(
      accountId: 'account-a',
      profile: profile,
      startDate: start,
    );
    final b = generator.generate(
      accountId: 'account-b',
      profile: profile,
      startDate: start,
    );
    expect(a.map((p) => p.scheduledDate.weekday).toSet(), {2, 6});
    expect(a.first.id, isNot(b.first.id));
  });
  test(
    'calendar scheduling preserves weekdays across daylight saving time',
    () {
      final profile = OnboardingDraft(
        goal: 'strength',
        experience: 'beginner',
        equipment: 'full_gym',
        trainingDays: 3,
        preferredDays: [1, 4, 7],
        sessionMinutes: 30,
      );
      final plans = generator.generate(
        accountId: 'account-a',
        profile: profile,
        startDate: DateTime(2027, 3, 1),
      );
      expect(plans.map((p) => p.scheduledDate.weekday).toList(), [
        1,
        4,
        7,
        1,
        4,
        7,
        1,
        4,
        7,
        1,
        4,
        7,
      ]);
    },
  );
  test('plural custom equipment is recognized without assuming a full gym', () {
    final profile = OnboardingDraft(
      goal: 'strength',
      experience: 'intermediate',
      equipment: 'custom',
      customEquipment: ['Dumbbells'],
      trainingDays: 3,
      sessionMinutes: 30,
    );
    final plans = generator.generate(
      accountId: 'account-a',
      profile: profile,
      startDate: start,
    );
    final exercises = plans
        .expand((p) => p.exercises)
        .map((e) => curatedExercises.singleWhere((item) => item.id == e.id));
    expect(exercises.any((e) => e.equipment.contains('dumbbell')), isTrue);
    expect(
      exercises.every((e) => e.availableWith({'bodyweight', 'dumbbell'})),
      isTrue,
    );
  });
}
