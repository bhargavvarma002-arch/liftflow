import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/app/theme/app_spacing.dart';
import 'package:liftflow/core/formatting/duration_formatter.dart';
import 'package:liftflow/features/workout/application/workout_session_controller.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_repository.dart';
import 'package:liftflow/features/workout/presentation/screens/active_workout_screen.dart';
import 'package:liftflow/features/workout/presentation/widgets/exercise_preview_tile.dart';
import 'package:liftflow/features/workout/presentation/widgets/primary_action_button.dart';

class TodayWorkoutScreen extends StatefulWidget {
  const TodayWorkoutScreen({super.key, required this.repository});

  final WorkoutRepository repository;

  @override
  State<TodayWorkoutScreen> createState() => _TodayWorkoutScreenState();
}

class _TodayWorkoutScreenState extends State<TodayWorkoutScreen> {
  late final WorkoutPlan _plan;
  WorkoutSessionController? _sessionController;

  @override
  void initState() {
    super.initState();
    _plan = widget.repository.getTodayWorkout();
  }

  Future<void> _openWorkout() async {
    final controller = _sessionController ??= WorkoutSessionController(
      plan: _plan,
    );
    await Navigator.of(context, rootNavigator: true).push<void>(
      CupertinoPageRoute(
        builder: (_) => ActiveWorkoutScreen(controller: controller),
      ),
    );

    if (!mounted) {
      return;
    }
    if (controller.state.isCompleted) {
      controller.dispose();
      _sessionController = null;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _sessionController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasActiveSession = _sessionController != null;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.large,
                    AppSpacing.large,
                    AppSpacing.large,
                    112,
                  ),
                  sliver: SliverList.list(
                    children: [
                      Text(
                        _formatDate(_plan.scheduledDate).toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.blue,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.small),
                      Text(
                        "Today's Workout",
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: AppSpacing.xSmall),
                      Text(
                        'Everything is ready. Just lift.',
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: AppColors.secondaryText),
                      ),
                      const SizedBox(height: AppSpacing.large),
                      _WorkoutHero(plan: _plan),
                      const SizedBox(height: AppSpacing.xLarge),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Workout plan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              '${_plan.totalSets} total sets',
                              maxLines: 1,
                              textAlign: TextAlign.end,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.small),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            for (
                              var index = 0;
                              index < _plan.exercises.length;
                              index++
                            ) ...[
                              ExercisePreviewTile(
                                exercise: _plan.exercises[index],
                                index: index + 1,
                              ),
                              if (index < _plan.exercises.length - 1)
                                const Divider(height: 1),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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
              child: PrimaryActionButton(
                label: hasActiveSession ? 'Resume Workout' : 'Start Workout',
                icon: CupertinoIcons.arrow_right,
                onPressed: _openWorkout,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }
}

class _WorkoutHero extends StatelessWidget {
  const _WorkoutHero({required this.plan});

  final WorkoutPlan plan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plan.name,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            plan.focus,
            style: const TextStyle(color: Color(0xFFB8C6DA), fontSize: 15),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  icon: CupertinoIcons.square_stack_3d_up,
                  value: '${plan.exercises.length}',
                  label: 'Exercises',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroStat(
                  icon: CupertinoIcons.clock,
                  value: formatDuration(plan.estimatedDuration),
                  label: 'Estimated',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(24),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.teal, size: 19),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFB8C6DA), fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
