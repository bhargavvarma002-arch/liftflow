import 'dart:convert';

import 'package:liftflow/features/exercises/domain/exercise_definition.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:uuid/uuid.dart';

class PlanGenerationFailure implements Exception {
  const PlanGenerationFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// A reproducible, local rules-based draft. It does not claim AI generation,
/// assign personal starting weights, persist a plan, or grant premium access.
class RulesPlanGenerator {
  const RulesPlanGenerator(this.catalog);
  final List<ExerciseDefinition> catalog;

  List<WorkoutPlan> generate({
    required String accountId,
    required OnboardingDraft profile,
    required DateTime startDate,
  }) {
    if (accountId.isEmpty) {
      throw const PlanGenerationFailure('Sign in to create a plan.');
    }
    final days = profile.trainingDays;
    final minutes = profile.sessionMinutes;
    if (days == null ||
        days < 2 ||
        days > 6 ||
        minutes == null ||
        minutes < 30 ||
        minutes > 90 ||
        !OnboardingDraft.experiences.contains(profile.experience) ||
        !OnboardingDraft.goals.contains(profile.goal)) {
      throw const PlanGenerationFailure(
        'Complete your goal, experience, schedule and session length first.',
      );
    }
    final equipment = _equipment(profile);
    final choices = catalog
        .where(
          (e) =>
              e.tracking != ExerciseTracking.duration &&
              e.availableWith(equipment) &&
              !profile.excludedExercises.contains(e.id),
        )
        .toList();
    if (choices.length < 2) {
      throw const PlanGenerationFailure(
        'Not enough exercises match your equipment and exclusions.',
      );
    }
    final weekdays =
        profile.preferredDays.isEmpty
              ? _defaultDays(days)
              : [...profile.preferredDays]
          ..sort();
    if (weekdays.length != days ||
        weekdays.toSet().length != days ||
        weekdays.any((day) => day < 1 || day > 7)) {
      throw const PlanGenerationFailure(
        'Choose the same number of training days as your schedule.',
      );
    }
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final monday = start.weekday == DateTime.monday
        ? start
        : DateTime(start.year, start.month, start.day + 8 - start.weekday);
    final fingerprint = jsonEncode({
      'account': accountId,
      'goal': profile.goal,
      'experience': profile.experience,
      'equipment': equipment.toList()..sort(),
      'days': weekdays,
      'minutes': minutes,
      'excluded': profile.excludedExercises.toList()..sort(),
      'preferred': profile.preferredExercises.toList()..sort(),
      'start': monday.toIso8601String(),
      'version': 1,
    });
    const uuid = Uuid();
    final workouts = <WorkoutPlan>[];
    for (var week = 0; week < 4; week++) {
      for (var dayIndex = 0; dayIndex < weekdays.length; dayIndex++) {
        final date = DateTime(
          monday.year,
          monday.month,
          monday.day + week * 7 + weekdays[dayIndex] - 1,
        );
        final focus = days <= 3
            ? 'Full body'
            : dayIndex.isEven
            ? 'Upper body'
            : 'Lower body';
        final patterns = switch (focus) {
          'Upper body' => [
            'horizontal push',
            'horizontal pull',
            'vertical push',
            'vertical pull',
            'accessory',
            'core',
          ],
          'Lower body' => [
            'squat',
            'hinge',
            'lunge',
            'hip extension',
            'accessory',
            'core',
          ],
          _ => [
            'squat',
            'hinge',
            'horizontal push',
            'horizontal pull',
            'vertical pull',
            'core',
          ],
        };
        final limit = (minutes ~/ 10).clamp(2, 6);
        final selected = <ExerciseDefinition>[];
        for (var slot = 0; slot < limit; slot++) {
          var candidates = choices
              .where(
                (e) =>
                    !selected.any((chosen) => chosen.id == e.id) &&
                    e.pattern == patterns[slot],
              )
              .toList();
          if (candidates.isEmpty) {
            candidates = choices
                .where(
                  (e) =>
                      !selected.any((chosen) => chosen.id == e.id) &&
                      (focus == 'Full body' ||
                          (focus == 'Upper body' ? _upper(e) : _lower(e))),
                )
                .toList();
          }
          if (candidates.isEmpty) break;
          candidates.sort((a, b) {
            final ap = profile.preferredExercises.contains(a.id) ? 0 : 1;
            final bp = profile.preferredExercises.contains(b.id) ? 0 : 1;
            final preference = ap.compareTo(bp);
            return preference != 0 ? preference : a.id.compareTo(b.id);
          });
          // Rotate the deterministic candidate pool across sessions. Prefer
          // favorites without fabricating previous performance or loads.
          final favorites = candidates
              .where((e) => profile.preferredExercises.contains(e.id))
              .toList();
          final pool = favorites.isEmpty ? candidates : favorites;
          selected.add(pool[(week + dayIndex + slot) % pool.length]);
        }
        if (selected.length < 2) {
          throw const PlanGenerationFailure(
            'Not enough compatible exercises for each training day.',
          );
        }
        final key = '$fingerprint:$week:$dayIndex';
        final sets = profile.experience == 'beginner' ? 2 : 3;
        workouts.add(
          WorkoutPlan(
            id: uuid.v5(Namespace.url.value, 'liftflow:plan-version:$key'),
            planId: uuid.v5(Namespace.url.value, 'liftflow:plan:$key'),
            version: 1,
            name: '$focus ${dayIndex + 1}',
            focus: focus,
            scheduledDate: date,
            estimatedDuration: Duration(
              minutes: (selected.length * 8 + 6).clamp(0, minutes),
            ),
            exercises: [
              for (final e in selected)
                e.toPrescription(
                  sets: sets,
                  reps: profile.goal == 'strength' ? 6 : 8,
                ),
            ],
          ),
        );
      }
    }
    return List.unmodifiable(workouts);
  }

  static bool _upper(ExerciseDefinition e) => const {
    'chest',
    'back',
    'shoulders',
    'biceps',
    'triceps',
    'abdominals',
  }.contains(e.primaryMuscle);
  static bool _lower(ExerciseDefinition e) => const {
    'quadriceps',
    'hamstrings',
    'glutes',
    'calves',
    'abdominals',
  }.contains(e.primaryMuscle);
  static Set<String> _equipment(OnboardingDraft profile) =>
      switch (profile.equipment) {
        'full_gym' => {
          'bodyweight',
          'barbell',
          'dumbbell',
          'kettlebell',
          'pullup_bar',
          'cable',
          'machine',
        },
        'barbell_rack' => {'bodyweight', 'barbell'},
        'dumbbells' => {'bodyweight', 'dumbbell'},
        'bodyweight' => {'bodyweight'},
        'custom' => {
          'bodyweight',
          ...profile.customEquipment.map(_normalizeEquipment),
        },
        _ => throw const PlanGenerationFailure(
          'Choose the equipment available to you.',
        ),
      };
  static String _normalizeEquipment(String value) =>
      switch (value.trim().toLowerCase()) {
        'dumbbells' => 'dumbbell',
        'barbells' => 'barbell',
        'kettlebells' => 'kettlebell',
        'machines' => 'machine',
        'cables' => 'cable',
        'pull-up bar' || 'pull up bar' => 'pullup_bar',
        final value => value,
      };
  static List<int> _defaultDays(int days) => switch (days) {
    2 => [1, 4],
    3 => [1, 3, 5],
    4 => [1, 2, 4, 5],
    5 => [1, 2, 3, 5, 6],
    _ => [1, 2, 3, 4, 5, 6],
  };
}
