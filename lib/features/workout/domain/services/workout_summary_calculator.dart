import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';
import 'package:liftflow/features/workout/domain/models/workout_summary.dart';
import 'package:liftflow/features/workout/domain/services/progression_preview_calculator.dart';

class WorkoutSummaryCalculator {
  const WorkoutSummaryCalculator({
    this.progressionCalculator = const ProgressionPreviewCalculator(),
  });

  final ProgressionPreviewCalculator progressionCalculator;

  WorkoutSummary calculate(WorkoutSessionState state) {
    final exerciseSummaries = state.plan.exercises
        .map((exercise) {
          final sets = state.completedSets
              .where((set) => set.exerciseId == exercise.id)
              .toList();
          return ExerciseSummary(
            exerciseId: exercise.id,
            name: exercise.name,
            completedSets: sets.length,
            plannedSets: exercise.targetSets,
            volumeKg: exercise.isExternalLoad
                ? sets.fold<double>(0, (total, set) => total + set.volumeKg)
                : 0,
          );
        })
        .toList(growable: false);

    return WorkoutSummary(
      workoutName: state.plan.name,
      duration: state.completedDuration ?? Duration.zero,
      totalVolumeKg: exerciseSummaries.fold<double>(
        0,
        (total, exercise) => total + exercise.volumeKg,
      ),
      completedSetCount: state.completedSets.length,
      totalSetCount: state.plan.totalSets,
      exercises: exerciseSummaries,
      nextWorkout: progressionCalculator.calculate(state),
    );
  }
}
