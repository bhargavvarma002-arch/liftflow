import 'package:flutter/material.dart';
import 'package:liftflow/core/formatting/weight_formatter.dart';
import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:liftflow/features/workout/application/workout_session_controller.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';
import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/presentation/screens/quick_workout_builder.dart';
import 'package:liftflow/features/workout/presentation/widgets/set_edit_dialog.dart';

/// Edits only this session's snapshots. Past plans and completed logs are never
/// replaced when the user reorders or adds an exercise.
class WorkoutToolsScreen extends StatefulWidget {
  const WorkoutToolsScreen({
    super.key,
    required this.controller,
    required this.store,
    this.imperial = false,
  });
  final WorkoutSessionController controller;
  final DriftWorkoutStore store;
  final bool imperial;
  @override
  State<WorkoutToolsScreen> createState() => _WorkoutToolsScreenState();
}

class _WorkoutToolsScreenState extends State<WorkoutToolsScreen> {
  late final notes = TextEditingController(text: widget.controller.state.notes);
  @override
  void dispose() {
    notes.dispose();
    super.dispose();
  }

  Future<void> _change(Future<bool> Function() action) async {
    final ok = await action();
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save the change. Saved sets must be retained; pause must be ended before editing exercises.',
          ),
        ),
      );
    } else if (widget.controller.state.isCompleted) {
      Navigator.pop(context);
    }
  }

  Widget _bound(Widget child) => widget.store.userId == null
      ? child
      : AccountBoundScreen(userId: widget.store.userId!, child: child);
  Future<void> _add() async {
    final plan = await Navigator.push<WorkoutPlan>(
      context,
      MaterialPageRoute(builder: (_) => _bound(const QuickWorkoutBuilder())),
    );
    if (plan == null || !mounted) return;
    await _change(
      () => widget.controller.mutate(
        (s) => widget.store.replaceExercises(s, [
          ...s.plan.exercises,
          ...plan.exercises.where(
            (e) => !s.plan.exercises.any((old) => old.id == e.id),
          ),
        ]),
      ),
    );
  }

  Future<void> _finish(bool abandon) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(abandon ? 'Abandon workout?' : 'Finish workout now?'),
        content: Text(
          abandon
              ? 'Saved sets remain in history as an abandoned workout. This workout will stop.'
              : 'Only the sets you actually logged will count. Unfinished sets will not be filled in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(abandon ? 'Abandon' : 'Finish'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final ok = await widget.controller.mutate(
      abandon ? widget.store.abandonSession : widget.store.finishSession,
    );
    if (ok && mounted) Navigator.pop(context);
  }

  Future<void> _move(int from, int to) => _change(
    () => widget.controller.mutate((s) {
      final list = [...s.plan.exercises];
      list.insert(to, list.removeAt(from));
      return widget.store.replaceExercises(s, list);
    }),
  );
  Future<void> _targets(int index, int delta) => _change(
    () => widget.controller.mutate((s) {
      final list = [...s.plan.exercises];
      final e = list[index];
      list[index] = ExercisePrescription(
        id: e.id,
        prescriptionId: e.prescriptionId,
        name: e.name,
        targetSets: (e.targetSets + delta).clamp(1, 20),
        targetReps: e.targetReps,
        targetWeightKg: e.targetWeightKg,
        restDuration: e.restDuration,
        progressionIncrementKg: e.progressionIncrementKg,
        isExternalLoad: e.isExternalLoad,
      );
      return widget.store.replaceExercises(s, list);
    }),
  );
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final state = widget.controller.state;
      final available = !widget.controller.isSaving;
      return Scaffold(
        appBar: AppBar(title: const Text('Manage workout')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FilledButton.tonal(
              onPressed: available
                  ? () => _change(
                      () => widget.controller.mutate(
                        state.isPaused
                            ? widget.store.resumeSession
                            : widget.store.pauseSession,
                      ),
                    )
                  : null,
              child: Text(state.isPaused ? 'Resume workout' : 'Pause workout'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notes,
              maxLength: 2000,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Workout notes (private)',
              ),
            ),
            OutlinedButton(
              onPressed: available
                  ? () => _change(
                      () => widget.controller.mutate(
                        (s) => widget.store.updateNotes(s, notes.text),
                      ),
                    )
                  : null,
              child: const Text('Save notes'),
            ),
            const SizedBox(height: 12),
            const Text('Rest timer'),
            Wrap(
              spacing: 8,
              children: [
                for (final seconds in [0, 60, 90, 120, 180])
                  ActionChip(
                    label: Text(seconds == 0 ? 'Off' : '${seconds}s'),
                    onPressed: available
                        ? () => _change(
                            () => widget.controller.mutate(
                              (s) => widget.store.setRest(
                                s,
                                seconds == 0
                                    ? null
                                    : Duration(seconds: seconds),
                              ),
                            ),
                          )
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Exercise order',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Text(
              'Saved exercises stay in this session. Skip one and add an alternative to substitute it.',
            ),
            for (var i = 0; i < state.plan.exercises.length; i++) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(state.plan.exercises[i].name),
                subtitle: Text(
                  '${state.plan.exercises[i].targetSets} sets · ${state.plan.exercises[i].targetReps} reps${state.skippedExerciseIds.contains(state.plan.exercises[i].prescriptionId) ? ' · Skipped' : ''}',
                ),
                onTap: available && !state.isPaused
                    ? () async {
                        final ok = await widget.controller.mutate(
                          (s) => widget.store.selectExercise(s, i),
                        );
                        if (ok && context.mounted) Navigator.pop(context);
                      }
                    : null,
              ),
              Wrap(
                spacing: 8,
                children: [
                  IconButton(
                    tooltip: 'Move exercise ${i + 1} up',
                    onPressed: available && !state.isPaused && i > 0
                        ? () => _move(i, i - 1)
                        : null,
                    icon: const Icon(Icons.arrow_upward),
                  ),
                  IconButton(
                    tooltip: 'Move exercise ${i + 1} down',
                    onPressed:
                        available &&
                            !state.isPaused &&
                            i < state.plan.exercises.length - 1
                        ? () => _move(i, i + 1)
                        : null,
                    icon: const Icon(Icons.arrow_downward),
                  ),
                  IconButton(
                    tooltip: 'Remove target set from exercise ${i + 1}',
                    onPressed: available && !state.isPaused
                        ? () => _targets(i, -1)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  IconButton(
                    tooltip: 'Add target set to exercise ${i + 1}',
                    onPressed: available && !state.isPaused
                        ? () => _targets(i, 1)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                  TextButton(
                    onPressed: available && !state.isPaused
                        ? () => _change(
                            () => widget.controller.mutate(
                              (s) => widget.store.skipExercise(s, index: i),
                            ),
                          )
                        : null,
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ],
            OutlinedButton.icon(
              onPressed: available && !state.isPaused ? _add : null,
              icon: const Icon(Icons.add),
              label: const Text('Add exercises'),
            ),
            const SizedBox(height: 20),
            Text('Saved sets', style: Theme.of(context).textTheme.titleLarge),
            for (final set in state.completedSets)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${state.plan.exercises.firstWhere((e) => e.prescriptionId == set.sessionExerciseId).name} · Set ${set.setNumber}',
                ),
                subtitle: Text(
                  '${formatWeight(set.weightKg, imperial: widget.imperial)} × ${set.reps} · ${setTypeLabel(set.setType)}',
                ),
                trailing: const Icon(Icons.edit_outlined),
                onTap: available
                    ? () async {
                        final edited = await showSetEditor(
                          context,
                          set,
                          userId: widget.store.userId,
                          imperial: widget.imperial,
                        );
                        if (edited == null || !mounted) return;
                        await _change(
                          () => widget.controller.mutate(
                            (s) => widget.store.editLoggedSet(
                              s.sessionId,
                              set.id,
                              weightKg: edited.weightKg,
                              reps: edited.reps,
                              setType: edited.type,
                              rpe: edited.rpe,
                              rir: edited.rir,
                              clearEffort: true,
                            ),
                          ),
                        );
                      }
                    : null,
              ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: available ? () => _finish(false) : null,
              child: const Text('Finish workout early'),
            ),
            TextButton(
              onPressed: available ? () => _finish(true) : null,
              child: const Text('Abandon workout'),
            ),
          ],
        ),
      );
    },
  );
}
