import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';
import 'package:liftflow/features/workout/domain/models/workout_summary.dart';

class ProgressionPreviewCalculator {
  const ProgressionPreviewCalculator();

  List<NextExercisePreview> calculate(WorkoutSessionState state) {
    return state.plan.exercises
        .map((exercise) {
          final sets = state.completedSets
              .where((set) => set.exerciseId == exercise.id)
              .toList();
          final hitTarget =
              sets.length == exercise.targetSets &&
              sets.every(
                (set) =>
                    set.reps >= exercise.targetReps &&
                    set.weightKg >= exercise.targetWeightKg,
              );
          final nextWeight = hitTarget
              ? exercise.targetWeightKg + exercise.progressionIncrementKg
              : exercise.targetWeightKg;
          final explanation = hitTarget
              ? 'Target complete — add ${_formatIncrement(exercise.progressionIncrementKg)} next time.'
              : 'Repeat this weight and build consistency.';

          return NextExercisePreview(
            exerciseId: exercise.id,
            name: exercise.name,
            currentWeightKg: exercise.targetWeightKg,
            nextWeightKg: nextWeight,
            explanation: explanation,
          );
        })
        .toList(growable: false);
  }

  String _formatIncrement(double incrementKg) {
    if (incrementKg == incrementKg.roundToDouble()) {
      return '${incrementKg.toInt()} kg';
    }
    return '${incrementKg.toStringAsFixed(1)} kg';
  }
}
