import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';
import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';
import 'package:liftflow/features/workout/presentation/screens/workout_tools_screen.dart';
import 'package:liftflow/features/workout/presentation/widgets/set_edit_dialog.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/app/theme/app_spacing.dart';
import 'package:liftflow/core/formatting/weight_formatter.dart';
import 'package:liftflow/features/workout/application/workout_session_controller.dart';
import 'package:liftflow/features/workout/domain/services/workout_summary_calculator.dart';
import 'package:liftflow/features/workout/presentation/screens/workout_summary_screen.dart';
import 'package:liftflow/features/workout/presentation/widgets/exercise_progress_header.dart';
import 'package:liftflow/features/workout/presentation/widgets/primary_action_button.dart';
import 'package:liftflow/features/workout/presentation/widgets/rest_timer_bar.dart';
import 'package:liftflow/features/workout/presentation/widgets/set_logging_row.dart';
import 'package:liftflow/features/workout/presentation/widgets/value_adjuster.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  const ActiveWorkoutScreen({
    super.key,
    required this.controller,
    this.allowEditing = false,
    this.imperial = false,
  });

  final WorkoutSessionController controller;
  final bool allowEditing;
  final bool imperial;

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen>
    with WidgetsBindingObserver {
  bool _isNavigatingToSummary = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.controller.refreshRestTimer());
    }
  }

  Future<void> _completeSet([EditedSet? edited]) async {
    final saved = await widget.controller.completeCurrentSet(
      setType: edited?.type ?? WorkoutSetType.working,
      rpe: edited?.rpe,
      rir: edited?.rir,
    );
    if (!mounted) {
      return;
    }
    if (!saved) {
      final message = widget.controller.errorMessage;
      if (message != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
      return;
    }
    await _showSummary();
  }

  Future<void> _showSummary() async {
    if (!mounted ||
        !widget.controller.state.isCompleted ||
        _isNavigatingToSummary) {
      return;
    }

    _isNavigatingToSummary = true;
    final summary = const WorkoutSummaryCalculator().calculate(
      widget.controller.state,
    );
    final result = await Navigator.of(context).push<WorkoutSummaryResult>(
      CupertinoPageRoute(
        builder: (_) {
          final store = widget.controller.repository;
          final screen = WorkoutSummaryScreen(
            summary: summary,
            allowSharing: widget.allowEditing,
            imperial: widget.imperial,
            userId: store is DriftWorkoutStore ? store.userId : null,
          );
          return store is DriftWorkoutStore && store.userId != null
              ? AccountBoundScreen(userId: store.userId!, child: screen)
              : screen;
        },
      ),
    );

    if (!mounted) {
      return;
    }
    if (result == WorkoutSummaryResult.undo) {
      await widget.controller.undoLastSet();
      _isNavigatingToSummary = false;
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _tools() async {
    final store = widget.controller.repository;
    if (store is! DriftWorkoutStore) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) {
          final tools = WorkoutToolsScreen(
            controller: widget.controller,
            store: store,
            imperial: widget.imperial,
          );
          return store.userId == null
              ? tools
              : AccountBoundScreen(userId: store.userId!, child: tools);
        },
      ),
    );
    if (!mounted) return;
    if (widget.controller.state.status == WorkoutSessionStatus.abandoned) {
      Navigator.pop(context);
    } else {
      await _showSummary();
    }
  }

  Future<void> _advancedSet() async {
    final state = widget.controller.state;
    final store = widget.controller.repository;
    final edited = await showSetEditor(
      context,
      LoggedSet(
        id: '',
        sessionExerciseId: state.activeExercise.prescriptionId ?? '',
        exerciseId: state.activeExercise.id,
        setNumber: state.activeSetIndex + 1,
        setType: WorkoutSetType.working,
        targetReps: state.activeExercise.targetReps,
        targetWeightKg: state.activeExercise.targetWeightKg,
        reps: state.currentReps,
        weightKg: state.currentWeightKg,
        completedAt: DateTime.now(),
      ),
      imperial: widget.imperial,
      userId: store is DriftWorkoutStore ? store.userId : null,
    );
    if (edited == null || !mounted) return;
    final ok = await widget.controller.mutate(
      (s) => store.updateDraft(
        state: s,
        weightKg: edited.weightKg,
        reps: edited.reps,
      ),
    );
    if (ok && mounted) await _completeSet(edited);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final state = widget.controller.state;
        final exercise = state.activeExercise;
        final restRemaining = widget.controller.remainingRest;

        return Scaffold(
          appBar: AppBar(
            actions: widget.allowEditing
                ? [
                    IconButton(
                      tooltip: 'Set options',
                      onPressed: widget.controller.isSaving || state.isPaused
                          ? null
                          : _advancedSet,
                      icon: const Icon(Icons.tune),
                    ),
                    IconButton(
                      tooltip: 'Manage workout',
                      onPressed: widget.controller.isSaving ? null : _tools,
                      icon: const Icon(Icons.more_horiz),
                    ),
                  ]
                : null,
            title: Text(
              state.plan.name,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          body: SafeArea(
            top: false,
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 128),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExerciseProgressHeader(state: state),
                      const SizedBox(height: AppSpacing.xLarge),
                      Text(
                        exercise.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${exercise.targetSets} sets × ${exercise.targetReps} reps at ${formatWeight(exercise.targetWeightKg, imperial: widget.imperial)}',
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: AppColors.secondaryText),
                      ),
                      const SizedBox(height: AppSpacing.large),
                      for (
                        var setIndex = 0;
                        setIndex < exercise.targetSets;
                        setIndex++
                      ) ...[
                        SetLoggingRow(
                          setNumber: setIndex + 1,
                          imperial: widget.imperial,
                          isExternalLoad: exercise.isExternalLoad,
                          targetReps: exercise.targetReps,
                          targetWeightKg: exercise.targetWeightKg,
                          isCurrent: setIndex == state.activeSetIndex,
                          loggedSet: state.loggedSetFor(
                            exercise.id,
                            setIndex + 1,
                          ),
                        ),
                        if (setIndex < exercise.targetSets - 1)
                          const SizedBox(height: 9),
                      ],
                      const SizedBox(height: AppSpacing.large),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final weightAdjuster = ValueAdjuster(
                            label: 'Weight',
                            value: formatWeight(
                              state.currentWeightKg,
                              imperial: widget.imperial,
                            ),
                            decrementLabel: '−2.5',
                            incrementLabel: '+2.5',
                            onDecrement: () => widget.controller.adjustWeight(
                              -2.5 / (widget.imperial ? 2.20462262185 : 1),
                            ),
                            onIncrement: () => widget.controller.adjustWeight(
                              2.5 / (widget.imperial ? 2.20462262185 : 1),
                            ),
                          );
                          final repsAdjuster = ValueAdjuster(
                            label: 'Reps',
                            value: '${state.currentReps}',
                            decrementLabel: '−1',
                            incrementLabel: '+1',
                            onDecrement: () => widget.controller.adjustReps(-1),
                            onIncrement: () => widget.controller.adjustReps(1),
                          );

                          if (constraints.maxWidth < 360) {
                            return Column(
                              children: [
                                weightAdjuster,
                                const SizedBox(height: 12),
                                repsAdjuster,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: weightAdjuster),
                              const SizedBox(width: 12),
                              Expanded(child: repsAdjuster),
                            ],
                          );
                        },
                      ),
                      if (restRemaining > Duration.zero) ...[
                        const SizedBox(height: AppSpacing.medium),
                        RestTimerBar(
                          remaining: restRemaining,
                          canUndo: widget.controller.canUndo,
                          onSkip: widget.controller.skipRest,
                          onUndo: widget.controller.undoLastSet,
                        ),
                      ] else if (widget.controller.canUndo) ...[
                        const SizedBox(height: AppSpacing.small),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: widget.controller.isSaving
                                ? null
                                : widget.controller.undoLastSet,
                            icon: const Icon(Icons.undo_rounded, size: 18),
                            label: const Text('Undo last set'),
                          ),
                        ),
                      ],
                      if (widget.controller.errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.small),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            widget.controller.errorMessage!,
                            style: const TextStyle(color: AppColors.danger),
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
                  child: PrimaryActionButton(
                    label: state.isPaused ? 'Workout paused' : 'Complete Set',
                    icon: CupertinoIcons.check_mark,
                    isLoading: widget.controller.isSaving,
                    onPressed: widget.controller.isSaving || state.isPaused
                        ? null
                        : _completeSet,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
