import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/exercises/application/exercise_catalog_provider.dart';
import 'package:liftflow/features/exercises/domain/exercise_definition.dart';
import 'package:uuid/uuid.dart';

class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key});
  @override
  ConsumerState<ExerciseLibraryScreen> createState() =>
      _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  String query = '';
  String equipment = 'all';
  Future<void> _add() async {
    final userId = ref.read(authUserProvider).asData?.value?.id;
    if (userId == null) return;
    final exercise = await Navigator.push<ExerciseDefinition>(
      context,
      MaterialPageRoute(
        builder: (_) => AccountBoundScreen(
          userId: userId,
          child: const _CreateExerciseScreen(),
        ),
      ),
    );
    if (exercise == null ||
        !mounted ||
        ref.read(authRepositoryProvider).currentUser?.id != userId) {
      return;
    }
    try {
      await UserDocumentStore(
        database: ref.read(appDatabaseProvider),
        userId: userId,
      ).put('custom_exercise', exercise.id, exercise.toJson());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save exercise. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(authUserProvider).asData?.value?.id;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise library'),
        actions: [
          IconButton(
            tooltip: 'Add custom exercise',
            onPressed: userId == null ? null : _add,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => query = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String>(
              initialValue: equipment,
              decoration: const InputDecoration(labelText: 'Equipment'),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All equipment')),
                DropdownMenuItem(
                  value: 'bodyweight',
                  child: Text('Bodyweight'),
                ),
                DropdownMenuItem(value: 'barbell', child: Text('Barbell')),
                DropdownMenuItem(value: 'dumbbell', child: Text('Dumbbell')),
                DropdownMenuItem(value: 'cable', child: Text('Cable')),
                DropdownMenuItem(value: 'machine', child: Text('Machine')),
                DropdownMenuItem(
                  value: 'pullup_bar',
                  child: Text('Pull-up bar'),
                ),
                DropdownMenuItem(
                  value: 'kettlebell',
                  child: Text('Kettlebell'),
                ),
              ],
              onChanged: (value) => setState(() => equipment = value ?? 'all'),
            ),
          ),
          Expanded(
            child: ref
                .watch(exerciseCatalogProvider)
                .when(
                  skipLoadingOnReload: false,
                  skipLoadingOnRefresh: false,
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: TextButton(
                      onPressed: () => ref.invalidate(exerciseCatalogProvider),
                      child: const Text('Could not load exercises. Retry'),
                    ),
                  ),
                  data: (exercises) {
                    final matches = exercises
                        .where(
                          (exercise) =>
                              exercise.matches(query) &&
                              (equipment == 'all' ||
                                  exercise.equipment.contains(equipment)),
                        )
                        .toList();
                    if (matches.isEmpty) {
                      return const Center(
                        child: Text('No matching exercises.'),
                      );
                    }
                    return ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (context, index) {
                        final exercise = matches[index];
                        final owner = userId;
                        return ListTile(
                          title: Text(exercise.name),
                          subtitle: Text(
                            '${exercise.primaryMuscle} · ${exercise.equipment.join(', ')}${exercise.isCustom ? ' · Custom' : ''}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => owner == null
                                  ? _ExerciseDetails(exercise: exercise)
                                  : AccountBoundScreen(
                                      userId: owner,
                                      child: _ExerciseDetails(
                                        exercise: exercise,
                                      ),
                                    ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseDetails extends StatelessWidget {
  const _ExerciseDetails({required this.exercise});
  final ExerciseDefinition exercise;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(exercise.name)),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Target: ${exercise.primaryMuscle}'),
        const SizedBox(height: 8),
        Text('Equipment: ${exercise.equipment.join(', ')}'),
        const SizedBox(height: 24),
        Text('Instructions', style: Theme.of(context).textTheme.titleLarge),
        for (final instruction in exercise.instructions)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(instruction),
          ),
      ],
    ),
  );
}

class _CreateExerciseScreen extends StatefulWidget {
  const _CreateExerciseScreen();
  @override
  State<_CreateExerciseScreen> createState() => _CreateExerciseScreenState();
}

class _CreateExerciseScreenState extends State<_CreateExerciseScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final muscle = TextEditingController();
  final instructions = TextEditingController();
  String equipment = 'bodyweight';
  @override
  void dispose() {
    name.dispose();
    muscle.dispose();
    instructions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Custom exercise')),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: name,
            maxLength: 100,
            decoration: const InputDecoration(labelText: 'Exercise name'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter a name.' : null,
          ),
          TextFormField(
            controller: muscle,
            maxLength: 60,
            decoration: const InputDecoration(labelText: 'Primary muscle'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter a muscle group.' : null,
          ),
          DropdownButtonFormField<String>(
            initialValue: equipment,
            decoration: const InputDecoration(labelText: 'Equipment'),
            items: const [
              DropdownMenuItem(value: 'bodyweight', child: Text('Bodyweight')),
              DropdownMenuItem(value: 'barbell', child: Text('Barbell')),
              DropdownMenuItem(value: 'dumbbell', child: Text('Dumbbell')),
              DropdownMenuItem(value: 'cable', child: Text('Cable')),
              DropdownMenuItem(value: 'machine', child: Text('Machine')),
              DropdownMenuItem(value: 'kettlebell', child: Text('Kettlebell')),
            ],
            onChanged: (v) => setState(() => equipment = v ?? 'bodyweight'),
          ),
          TextFormField(
            controller: instructions,
            maxLength: 500,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Instructions'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter instructions.' : null,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              Navigator.pop(
                context,
                ExerciseDefinition(
                  id: const Uuid().v4(),
                  name: name.text.trim(),
                  primaryMuscle: muscle.text.trim(),
                  equipment: {equipment},
                  pattern: 'accessory',
                  instructions: [instructions.text.trim()],
                  tracking: equipment == 'bodyweight'
                      ? ExerciseTracking.bodyweight
                      : ExerciseTracking.weighted,
                  isCustom: true,
                ),
              );
            },
            child: const Text('Save exercise'),
          ),
        ],
      ),
    ),
  );
}
