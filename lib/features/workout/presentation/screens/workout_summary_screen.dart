import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liftflow/features/sharing/presentation/share_card_screen.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/app/theme/app_spacing.dart';
import 'package:liftflow/core/formatting/duration_formatter.dart';
import 'package:liftflow/core/formatting/weight_formatter.dart';
import 'package:liftflow/features/workout/domain/models/workout_summary.dart';
import 'package:liftflow/features/workout/presentation/widgets/primary_action_button.dart';
import 'package:liftflow/features/workout/presentation/widgets/summary_metric.dart';

enum WorkoutSummaryResult { done, undo }

class WorkoutSummaryScreen extends StatelessWidget {
  const WorkoutSummaryScreen({
    super.key,
    required this.summary,
    this.allowSharing = false,
    this.userId,
    this.imperial = false,
  });

  final WorkoutSummary summary;
  final bool allowSharing;
  final String? userId;
  final bool imperial;

  @override
  Widget build(BuildContext context) {
    final completionPercent = (summary.completionRate * 100).round();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: allowSharing
            ? [
                IconButton(
                  tooltip: 'Share workout',
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) {
                        final page = ShareCardScreen(
                          title: 'Workout complete',
                          metrics: {
                            'sets': '${summary.completedSetCount}',
                            'volume': formatVolume(
                              summary.totalVolumeKg,
                              imperial: imperial,
                            ),
                            'duration': formatDuration(summary.duration),
                          },
                        );
                        return userId == null
                            ? page
                            : AccountBoundScreen(userId: userId!, child: page);
                      },
                    ),
                  ),
                ),
              ]
            : null,
        title: const Text(
          'Workout Complete',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.paleTeal,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      CupertinoIcons.check_mark,
                      color: AppColors.teal,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Text(
                    'Strong work.',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${summary.workoutName} is in the books.',
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: AppSpacing.large),
                  Row(
                    children: [
                      SummaryMetric(
                        icon: CupertinoIcons.chart_bar_alt_fill,
                        value: formatVolume(
                          summary.totalVolumeKg,
                          imperial: imperial,
                        ),
                        label: 'Volume',
                      ),
                      const SizedBox(width: 10),
                      SummaryMetric(
                        icon: CupertinoIcons.checkmark_alt_circle_fill,
                        value: '$completionPercent%',
                        label: 'Complete',
                      ),
                      const SizedBox(width: 10),
                      SummaryMetric(
                        icon: CupertinoIcons.clock_fill,
                        value: formatDuration(summary.duration),
                        label: 'Duration',
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xLarge),
                  Text(
                    'Completed exercises',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        for (
                          var index = 0;
                          index < summary.exercises.length;
                          index++
                        ) ...[
                          _ExerciseSummaryRow(
                            exercise: summary.exercises[index],
                            imperial: imperial,
                          ),
                          if (index < summary.exercises.length - 1)
                            const Divider(height: 1),
                        ],
                      ],
                    ),
                  ),
                  if (summary.nextWorkout.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xLarge),
                    Text(
                      'Next workout preview',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Simple, explainable progression based on today.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.paleBlue,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          for (
                            var index = 0;
                            index < summary.nextWorkout.length;
                            index++
                          ) ...[
                            _NextWorkoutRow(
                              preview: summary.nextWorkout[index],
                              imperial: imperial,
                            ),
                            if (index < summary.nextWorkout.length - 1)
                              const Divider(
                                height: 25,
                                color: Color(0xFFCFE1F7),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pop(WorkoutSummaryResult.undo),
                    icon: const Icon(Icons.undo_rounded, size: 18),
                    label: const Text('Undo last set'),
                  ),
                  PrimaryActionButton(
                    label: 'Done',
                    onPressed: () =>
                        Navigator.of(context).pop(WorkoutSummaryResult.done),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExerciseSummaryRow extends StatelessWidget {
  const _ExerciseSummaryRow({required this.exercise, required this.imperial});

  final ExerciseSummary exercise;
  final bool imperial;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          const Icon(
            CupertinoIcons.checkmark_alt_circle_fill,
            color: AppColors.teal,
            size: 22,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${exercise.completedSets} of ${exercise.plannedSets} sets',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Text(
            formatVolume(exercise.volumeKg, imperial: imperial),
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _NextWorkoutRow extends StatelessWidget {
  const _NextWorkoutRow({required this.preview, required this.imperial});

  final NextExercisePreview preview;
  final bool imperial;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                preview.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 3),
              Text(
                preview.explanation,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          formatWeight(preview.nextWeightKg, imperial: imperial),
          style: const TextStyle(
            color: AppColors.blue,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
