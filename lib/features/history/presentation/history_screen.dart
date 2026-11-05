import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:liftflow/features/history/application/history_providers.dart';
import 'package:liftflow/features/progress/domain/training_analytics.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';
import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/presentation/widgets/set_edit_dialog.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Workout history')),
    body: ref
        .watch(workoutHistoryProvider)
        .when(
          skipLoadingOnReload: false,
          skipLoadingOnRefresh: false,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(workoutHistoryProvider),
              child: const Text('Could not load history. Retry'),
            ),
          ),
          data: (sessions) => sessions.isEmpty
              ? const Center(
                  child: Text('Completed workouts will appear here.'),
                )
              : ListView.builder(
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    return ListTile(
                      title: Text(session.plan.name),
                      subtitle: Text(
                        '${MaterialLocalizations.of(context).formatShortDate(session.startedAt.toLocal())} · ${session.isCompleted ? 'Completed' : 'Abandoned'} · ${session.completedSets.length} sets',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        final owner = ref
                            .read(driftWorkoutStoreProvider)
                            .userId;
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) {
                              final detail = SessionDetailScreen(
                                session: session,
                              );
                              return owner == null
                                  ? detail
                                  : AccountBoundScreen(
                                      userId: owner,
                                      child: detail,
                                    );
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
  );
}

class SessionDetailScreen extends ConsumerStatefulWidget {
  const SessionDetailScreen({super.key, required this.session});
  final WorkoutSessionState session;
  @override
  ConsumerState<SessionDetailScreen> createState() =>
      _SessionDetailScreenState();
}

class _SessionDetailScreenState extends ConsumerState<SessionDetailScreen> {
  late WorkoutSessionState session = widget.session;
  bool busy = false;
  Future<void> _edit(LoggedSet set) async {
    if (busy) return;
    final store = ref.read(driftWorkoutStoreProvider);
    final edited = await showSetEditor(context, set, userId: store.userId);
    if (edited == null || !mounted) return;
    setState(() => busy = true);
    try {
      final updated = await store.editLoggedSet(
        session.sessionId,
        set.id,
        weightKg: edited.weightKg,
        reps: edited.reps,
        setType: edited.type,
        rpe: edited.rpe,
        rir: edited.rir,
        clearEffort: true,
      );
      if (mounted) setState(() => session = updated);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not edit the set. Please retry.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _delete() async {
    if (busy) return;
    final store = ref.read(driftWorkoutStoreProvider);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete workout?'),
        content: const Text(
          'This removes the workout from your history and recalculates your progress.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      setState(() => busy = true);
      await store.deleteSession(session.sessionId);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not delete workout. Please retry.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(session.plan.name),
      actions: [
        IconButton(
          tooltip: 'Delete workout',
          onPressed: busy ? null : _delete,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          MaterialLocalizations.of(context)
              .formatFullDate(session.startedAt.toLocal()),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Text(
          '${session.completedSets.length} sets · ${TrainingAnalytics.sessionVolume(session).toStringAsFixed(1)} kg volume',
        ),
        const SizedBox(height: 16),
        for (final exercise in session.plan.exercises) ...[
          Text(exercise.name, style: Theme.of(context).textTheme.titleLarge),
          for (final set in session.completedSets.where(
            (set) => set.exerciseId == exercise.id,
          ))
            ListTile(
              dense: true,
              onTap: busy ? null : () => _edit(set),
              title: Text('Set ${set.setNumber} · ${set.reps} reps'),
              trailing: Text(
                exercise.isExternalLoad
                    ? '${set.weightKg.toStringAsFixed(1)} kg'
                    : 'Bodyweight',
              ),
            ),
          const SizedBox(height: 12),
        ],
      ],
    ),
  );
}
