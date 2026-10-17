import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';

class ExerciseProgressHeader extends StatelessWidget {
  const ExerciseProgressHeader({super.key, required this.state});

  final WorkoutSessionState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'EXERCISE ${state.activeExerciseIndex + 1} OF ${state.plan.exercises.length}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.blue,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${state.completedSets.length}/${state.plan.totalSets} sets',
              maxLines: 1,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: state.progress,
            minHeight: 7,
            backgroundColor: AppColors.border,
            color: AppColors.teal,
          ),
        ),
      ],
    );
  }
}
