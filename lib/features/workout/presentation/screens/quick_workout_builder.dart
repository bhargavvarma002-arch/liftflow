import 'package:liftflow/features/settings/application/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/features/exercises/application/exercise_catalog_provider.dart';
import 'package:liftflow/features/exercises/domain/exercise_definition.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:uuid/uuid.dart';

/// Builds a local manual workout from deliberate user selections. No sample
/// plan or suggested strength is inserted into a new user's account.
class QuickWorkoutBuilder extends ConsumerStatefulWidget {
  const QuickWorkoutBuilder({super.key, this.actionLabel = 'Start workout'});
  final String actionLabel;

  @override
  ConsumerState<QuickWorkoutBuilder> createState() =>
      _QuickWorkoutBuilderState();
}

class _QuickWorkoutBuilderState extends ConsumerState<QuickWorkoutBuilder> {
  final selected = <String, ExerciseDefinition>{};
  String query = '';

  void _start() {
    if (selected.isEmpty) return;
    final now = DateTime.now();
    const uuid = Uuid();
    Navigator.pop(
      context,
      WorkoutPlan(
        id: uuid.v4(),
        planId: uuid.v4(),
        version: 1,
        name: 'Quick workout',
        focus: 'Your selected exercises',
        scheduledDate: now,
        estimatedDuration: Duration(minutes: selected.length * 10),
        exercises: [
          for (final exercise in selected.values)
            exercise.toPrescription(
              restSeconds:
                  ref.read(appPreferencesProvider).asData?.value.restSeconds ??
                  90,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(exerciseCatalogProvider);
    final matches = (catalog.asData?.value ?? const <ExerciseDefinition>[])
        .where((exercise) => exercise.matches(query))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Choose exercises')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search exercises',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => query = value),
            ),
          ),
          if (catalog.isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (catalog.hasError)
            Expanded(
              child: Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(exerciseCatalogProvider),
                  child: const Text('Could not load exercises. Retry'),
                ),
              ),
            )
          else if (matches.isEmpty)
            const Expanded(child: Center(child: Text('No matching exercises.')))
          else
            Expanded(
              child: ListView.builder(
                itemCount: matches.length,
                itemBuilder: (context, index) {
                  final exercise = matches[index];
                  return CheckboxListTile(
                    title: Text(exercise.name),
                    subtitle: Text(exercise.primaryMuscle),
                    value: selected.containsKey(exercise.id),
                    onChanged: (value) => setState(() {
                      if (value == true) {
                        selected[exercise.id] = exercise;
                      } else {
                        selected.remove(exercise.id);
                      }
                    }),
                  );
                },
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: selected.isEmpty ? null : _start,
                  child: Text('${widget.actionLabel} (${selected.length})'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
