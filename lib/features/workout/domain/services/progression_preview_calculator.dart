import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';
import 'package:liftflow/features/workout/domain/models/workout_summary.dart';

class ProgressionPreviewCalculator {
  const ProgressionPreviewCalculator();

  List<NextExercisePreview> calculate(WorkoutSessionState state) {
    final previews = <NextExercisePreview>[];
    for (final exercise in state.plan.exercises) {
      if (!exercise.isExternalLoad) continue;
      final sets = state.completedSets
          .where(
            (set) =>
                set.exerciseId == exercise.id &&
                set.setType == WorkoutSetType.working,
          )
          .toList();
      if (sets.isEmpty) continue;
      final lastWeight = sets.last.weightKg;
      if (!lastWeight.isFinite || lastWeight <= 0) continue;
      final targetWeight = exercise.targetWeightKg > lastWeight
          ? exercise.targetWeightKg
          : lastWeight;
      final hitTarget =
          exercise.progressionIncrementKg > 0 &&
          sets.length >= exercise.targetSets &&
          sets.every(
            (set) =>
                set.reps >= exercise.targetReps &&
                set.weightKg >= targetWeight &&
                (set.rpe == null || set.rpe! < 9.5) &&
                (set.rir == null || set.rir! > 0),
          );
      previews.add(
        NextExercisePreview(
          exerciseId: exercise.id,
          name: exercise.name,
          currentWeightKg: lastWeight,
          nextWeightKg: hitTarget
              ? lastWeight + exercise.progressionIncrementKg
              : lastWeight,
          explanation: hitTarget
              ? 'Target complete — add ${_formatIncrement(exercise.progressionIncrementKg)} next time.'
              : 'Repeat this weight and build consistency.',
        ),
      );
    }
    return previews;
  }

  String _formatIncrement(double incrementKg) {
    if (incrementKg == incrementKg.roundToDouble()) {
      return '${incrementKg.toInt()} kg';
    }
    return '${incrementKg.toStringAsFixed(1)} kg';
  }
}
