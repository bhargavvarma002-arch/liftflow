import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/app/theme/app_spacing.dart';
import 'package:liftflow/core/formatting/duration_formatter.dart';
import 'package:liftflow/features/workout/application/workout_session_controller.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_repository.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_session_repository.dart';
import 'package:liftflow/features/workout/presentation/screens/active_workout_screen.dart';
import 'package:liftflow/features/workout/presentation/screens/quick_workout_builder.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';
import 'package:liftflow/features/workout/presentation/widgets/exercise_preview_tile.dart';
import 'package:liftflow/features/workout/presentation/widgets/primary_action_button.dart';
import 'package:liftflow/shared/design_system/app_state_view.dart';

class TodayWorkoutScreen extends StatefulWidget {
  const TodayWorkoutScreen({
    super.key,
    required this.repository,
    required this.sessionRepository,
    this.clock,
    this.enableHaptics = true,
    this.allowQuickWorkout = false,
    this.accountId,
    this.syncEpoch = 0,
    this.plansEpoch = 0,
    this.imperial = false,
  });

  final WorkoutRepository repository;
  final WorkoutSessionRepository sessionRepository;
  final NowProvider? clock;
  final bool allowQuickWorkout;
  final bool enableHaptics;
  final String? accountId;
  final int syncEpoch;
  final int plansEpoch;
  final bool imperial;

  @override
  State<TodayWorkoutScreen> createState() => _TodayWorkoutScreenState();
}

class _TodayWorkoutScreenState extends State<TodayWorkoutScreen> {
  WorkoutPlan? _plan;
  WorkoutSessionController? _sessionController;
  bool _isLoading = true;
  String? _loadError;
  int _generation = 0;
  bool _workoutOpen = false;
  bool _reloadOnReturn = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadLocalState());
  }

  @override
  void didUpdateWidget(covariant TodayWorkoutScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository) ||
        !identical(oldWidget.sessionRepository, widget.sessionRepository) ||
        oldWidget.accountId != widget.accountId) {
      _generation++;
      _sessionController?.dispose();
      _sessionController = null;
      _plan = null;
      unawaited(_loadLocalState());
    } else if (oldWidget.syncEpoch != widget.syncEpoch ||
        oldWidget.plansEpoch != widget.plansEpoch) {
      if (_workoutOpen) {
        _reloadOnReturn = true;
      } else {
        unawaited(_loadLocalState());
      }
    }
  }

  Widget _forAccount(Widget child, String? accountId) => accountId == null
      ? child
      : AccountBoundScreen(userId: accountId, child: child);

  Future<void> _loadLocalState() async {
    final generation = ++_generation;
    final repository = widget.repository;
    final sessionRepository = widget.sessionRepository;
    final clock = widget.clock;
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final recovered = await sessionRepository.recoverActiveSession();
      WorkoutPlan? plan = recovered?.plan;
      if (plan == null &&
          widget.allowQuickWorkout &&
          repository is DriftWorkoutStore) {
        final plans = await repository.listPlans();
        if (plans.isNotEmpty) {
          plan = await repository.getTodayWorkout();
        }
      } else {
        plan ??= await repository.getTodayWorkout();
      }
      if (!mounted || generation != _generation) {
        return;
      }
      _sessionController?.dispose();
      _sessionController = recovered == null
          ? null
          : WorkoutSessionController(
              initialState: recovered,
              repository: sessionRepository,
              now: clock,
              enableHaptics: widget.enableHaptics,
            );
      setState(() {
        _plan = recovered?.plan ?? plan;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || generation != _generation) {
        return;
      }
      setState(() {
        _loadError = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _createQuickWorkout() async {
    if (_sessionController != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Finish or resume your active workout first.'),
        ),
      );
      return;
    }
    final generation = _generation;
    final account = widget.accountId;
    final plan = await Navigator.of(context, rootNavigator: true)
        .push<WorkoutPlan>(
          CupertinoPageRoute(
            builder: (_) => _forAccount(const QuickWorkoutBuilder(), account),
          ),
        );
    if (plan == null || !mounted || generation != _generation) return;
    setState(() => _plan = plan);
    await _openWorkout();
  }

  Future<void> _openWorkout() async {
    final plan = _plan;
    if (plan == null) {
      return;
    }
    final generation = _generation;
    final account = widget.accountId;
    final repository = widget.sessionRepository;
    var controller = _sessionController;
    if (controller == null) {
      try {
        final session = await repository.startSession(plan);
        if (!mounted || generation != _generation) return;
        controller = WorkoutSessionController(
          initialState: session,
          repository: repository,
          now: widget.clock,
          enableHaptics: widget.enableHaptics,
        );
        _sessionController = controller;
      } catch (error) {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not start the workout. Please try again.'),
          ),
        );
        return;
      }
    }
    if (!mounted) {
      return;
    }
    final activeController = controller;
    _workoutOpen = true;
    await Navigator.of(context, rootNavigator: true).push<void>(
      CupertinoPageRoute(
        builder: (_) => _forAccount(
          ActiveWorkoutScreen(
            controller: activeController,
            allowEditing: widget.allowQuickWorkout,
            imperial: widget.imperial,
          ),
          account,
        ),
      ),
    );

    _workoutOpen = false;
    if (!mounted || generation != _generation) {
      return;
    }
    if (_reloadOnReturn) {
      _reloadOnReturn = false;
      await _loadLocalState();
      return;
    }
    if (activeController.state.status != WorkoutSessionStatus.active) {
      activeController.dispose();
      _sessionController = null;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _generation++;
    _sessionController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingState(label: 'Restoring your workout'),
      );
    }
    if (_loadError == null && _plan == null && widget.allowQuickWorkout) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Start your first workout',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Choose exercises and log your sets. Your workout is saved on this device.',
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _createQuickWorkout,
                    child: const Text('Create a quick workout'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (_loadError != null || _plan == null) {
      return Scaffold(
        body: ErrorState(
          title: 'Could not open your local workout',
          message: 'Your saved data remains on this device.',
          onRetry: _loadLocalState,
        ),
      );
    }

    final plan = _plan!;
    final hasActiveSession = _sessionController != null;

    return Scaffold(
      appBar: widget.allowQuickWorkout
          ? AppBar(
              actions: [
                TextButton.icon(
                  onPressed: _createQuickWorkout,
                  icon: const Icon(Icons.add),
                  label: const Text('Quick workout'),
                ),
              ],
            )
          : null,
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
                        _formatDate(plan.scheduledDate).toUpperCase(),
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
                      _WorkoutHero(plan: plan),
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
                              '${plan.totalSets} total sets',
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
                              index < plan.exercises.length;
                              index++
                            ) ...[
                              ExercisePreviewTile(
                                exercise: plan.exercises[index],
                                index: index + 1,
                              ),
                              if (index < plan.exercises.length - 1)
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
