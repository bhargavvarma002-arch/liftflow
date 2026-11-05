import 'package:flutter/material.dart';
import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/sharing/presentation/share_card_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/features/progress/presentation/widgets/training_trend_chart.dart';
import 'package:liftflow/features/history/application/history_providers.dart';
import 'package:liftflow/features/history/presentation/history_screen.dart';
import 'package:liftflow/features/progress/domain/training_analytics.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});
  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  int days = 30;
  String? exerciseId;
  String metric = 'weight';
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Progress'),
      actions: [
        TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
          ),
          child: const Text('History'),
        ),
      ],
    ),
    body: ref
        .watch(workoutHistoryProvider)
        .when(
          skipLoadingOnReload: false,
          skipLoadingOnRefresh: false,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(workoutHistoryProvider),
              child: const Text('Could not load progress. Retry'),
            ),
          ),
          data: (sessions) {
            final all = TrainingAnalytics(sessions);
            if (all.sessions.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Complete a workout to see your progress.'),
                ),
              );
            }
            final cutoff = days == 0
                ? null
                : DateTime.now().subtract(Duration(days: days));
            final filtered = all.since(cutoff);
            final records = all.currentRecords
                .where(
                  (record) => cutoff == null || !record.date.isBefore(cutoff),
                )
                .toList();
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 7, label: Text('7d')),
                    ButtonSegment(value: 30, label: Text('30d')),
                    ButtonSegment(value: 90, label: Text('90d')),
                    ButtonSegment(value: 0, label: Text('All')),
                  ],
                  selected: {days},
                  onSelectionChanged: (values) =>
                      setState(() => days = values.first),
                ),
                const SizedBox(height: 24),
                Text(
                  'Your training',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _metric('Workouts', '${filtered.sessions.length}'),
                    _metric('Sets', '${filtered.completedSets}'),
                    _metric('Minutes', '${filtered.workoutMinutes}'),
                    _metric(
                      'Volume',
                      '${filtered.volumeKg.toStringAsFixed(0)} kg',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Volume is weight × reps for exercises with external load.',
                ),
                const SizedBox(height: 24),
                Text(
                  'Volume over time',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TrainingTrendChart(
                  values: [
                    for (final session in filtered.sessions)
                      TrendValue(
                        session.startedAt,
                        TrainingAnalytics.sessionVolume(session),
                      ),
                  ],
                  unit: 'kg',
                ),
                Text(
                  '${all.weeklyStreak(DateTime.now())} consecutive training weeks',
                ),
                const SizedBox(height: 24),
                Text(
                  'Exercise progress',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                DropdownButtonFormField<String>(
                  initialValue: all.exerciseNames.containsKey(exerciseId)
                      ? exerciseId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Choose an exercise',
                  ),
                  items: [
                    for (final entry in all.exerciseNames.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                  ],
                  onChanged: (value) => setState(() => exerciseId = value),
                ),
                if (all.exerciseNames.containsKey(exerciseId)) ...[
                  DropdownButtonFormField<String>(
                    initialValue: metric,
                    decoration: const InputDecoration(labelText: 'Measurement'),
                    items: const [
                      DropdownMenuItem(
                        value: 'weight',
                        child: Text('Weight (kg)'),
                      ),
                      DropdownMenuItem(
                        value: 'reps',
                        child: Text('Repetitions'),
                      ),
                      DropdownMenuItem(
                        value: 'volume',
                        child: Text('Working-set volume (kg)'),
                      ),
                      DropdownMenuItem(
                        value: 'estimate',
                        child: Text('Estimated 1RM (kg)'),
                      ),
                    ],
                    onChanged: (value) => setState(() => metric = value!),
                  ),
                  if (metric == 'estimate')
                    const Text(
                      'An estimate from external-load sets of 1–10 reps, not a tested maximum.',
                    ),
                  TrainingTrendChart(
                    values: [
                      for (final point in filtered.exerciseHistory(exerciseId!))
                        if (metric != 'estimate' ||
                            point.estimatedOneRepMax != null)
                          TrendValue(point.date, switch (metric) {
                            'reps' => point.reps.toDouble(),
                            'volume' => point.volumeKg,
                            'estimate' => point.estimatedOneRepMax!,
                            _ => point.weightKg,
                          }),
                    ],
                    unit: metric == 'reps' ? 'reps' : 'kg',
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  'Personal records',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (records.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text('No records in this period.'),
                  ),
                for (final record in records)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () {
                      final owner = ref.read(driftWorkoutStoreProvider).userId;
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) {
                            final page = ShareCardScreen(
                              title: record.exerciseName,
                              metrics: {
                                record.label:
                                    '${record.value.toStringAsFixed(record.unitLabel == 'reps' ? 0 : 1)} ${record.unitLabel}',
                              },
                            );
                            return owner == null
                                ? page
                                : AccountBoundScreen(
                                    userId: owner,
                                    child: page,
                                  );
                          },
                        ),
                      );
                    },
                    title: Text(record.exerciseName),
                    subtitle: Text(record.label),
                    trailing: Text(
                      '${record.value.toStringAsFixed(record.unitLabel == 'reps' ? 0 : 1)} ${record.unitLabel}',
                    ),
                  ),
              ],
            );
          },
        ),
  );
  Widget _metric(String label, String value) => Container(
    width: 150,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 5),
        Text(label),
      ],
    ),
  );
}
