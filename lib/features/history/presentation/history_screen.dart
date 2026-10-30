import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/features/history/application/history_providers.dart';
import 'package:liftflow/features/progress/domain/training_analytics.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Workout history')),
    body: ref
        .watch(workoutHistoryProvider)
        .when(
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
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => SessionDetailScreen(session: session),
                        ),
                      ),
                    );
                  },
                ),
        ),
  );
}

class SessionDetailScreen extends ConsumerWidget {
  const SessionDetailScreen({super.key, required this.session});
  final WorkoutSessionState session;
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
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
    if (confirm != true || !context.mounted) return;
    try {
      await ref
          .read(driftWorkoutStoreProvider)
          .deleteSession(session.sessionId);
      if (context.mounted) Navigator.pop(context);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not delete workout. Please retry.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: Text(session.plan.name),
      actions: [
        IconButton(
          tooltip: 'Delete workout',
          onPressed: () => _delete(context, ref),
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
