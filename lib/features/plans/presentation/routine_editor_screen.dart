import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/presentation/screens/quick_workout_builder.dart';
import 'package:liftflow/features/workout/presentation/widgets/training_format.dart';
import 'package:uuid/uuid.dart';

class RoutineEditorScreen extends ConsumerStatefulWidget {
  const RoutineEditorScreen({
    super.key,
    required this.plan,
    this.editing = false,
    this.imperial = false,
  });
  final WorkoutPlan plan;
  final bool editing;
  final bool imperial;
  @override
  ConsumerState<RoutineEditorScreen> createState() =>
      _RoutineEditorScreenState();
}

class _ExerciseDraft {
  _ExerciseDraft(this.exercise, bool imperial)
    : sets = TextEditingController(text: '${exercise.targetSets}'),
      reps = TextEditingController(text: '${exercise.targetReps}'),
      weight = TextEditingController(
        text: (exercise.targetWeightKg * (imperial ? poundsPerKilogram : 1))
            .toStringAsFixed(2),
      ),
      rest = TextEditingController(text: '${exercise.restDuration.inSeconds}');
  final ExercisePrescription exercise;
  final TextEditingController sets, reps, weight, rest;
  void dispose() {
    sets.dispose();
    reps.dispose();
    weight.dispose();
    rest.dispose();
  }
}

class _RoutineEditorScreenState extends ConsumerState<RoutineEditorScreen> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.plan.name);
  late final exercises = [
    for (final e in widget.plan.exercises) _ExerciseDraft(e, widget.imperial),
  ];
  late DateTime date = DateUtils.dateOnly(widget.plan.scheduledDate);
  bool busy = false;
  @override
  void dispose() {
    name.dispose();
    for (final e in exercises) {
      e.dispose();
    }
    super.dispose();
  }

  String? _number(String? text, num min, num max, {bool whole = true}) {
    final value = num.tryParse(text ?? '');
    return value == null ||
            !value.isFinite ||
            value < min ||
            value > max ||
            (whole && value != value.toInt())
        ? 'Enter ${whole ? 'a whole number ' : ''}$min–$max'
        : null;
  }

  Future<void> _add() async {
    final owner = ref.read(authRepositoryProvider).currentUser?.id;
    if (owner == null) return;
    final selected = await Navigator.push<WorkoutPlan>(
      context,
      MaterialPageRoute(
        builder: (_) => AccountBoundScreen(
          userId: owner,
          child: const QuickWorkoutBuilder(actionLabel: 'Use exercises'),
        ),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      for (final e in selected.exercises) {
        if (!exercises.any((d) => d.exercise.id == e.id)) {
          exercises.add(_ExerciseDraft(e, widget.imperial));
        }
      }
    });
  }

  Future<void> _save() async {
    if (busy || !form.currentState!.validate() || exercises.isEmpty) return;
    final owner = ref.read(authRepositoryProvider).currentUser?.id;
    final store = ref.read(driftWorkoutStoreProvider);
    if (owner == null || store.userId != owner) return;
    setState(() => busy = true);
    try {
      await store.database.transaction(() async {
        final previous = await store.listPlans();
        if (!mounted ||
            ref.read(authRepositoryProvider).currentUser?.id != owner) {
          throw StateError('Account changed.');
        }
        final versions = previous
            .where((p) => p.planId == widget.plan.planId)
            .map((p) => p.version);
        final next = widget.editing && versions.isNotEmpty
            ? versions.reduce((a, b) => a > b ? a : b) + 1
            : 1;
        await store.savePlan(
          WorkoutPlan(
            id: const Uuid().v4(),
            planId: widget.editing ? widget.plan.planId : const Uuid().v4(),
            version: next,
            name: name.text.trim(),
            focus: 'Manual routine',
            scheduledDate: date,
            estimatedDuration: Duration(
              seconds: exercises.fold(
                0,
                (int sum, e) =>
                    sum +
                    int.parse(e.sets.text) * (int.parse(e.rest.text) + 45),
              ),
            ),
            exercises: [
              for (final d in exercises)
                ExercisePrescription(
                  id: d.exercise.id,
                  name: d.exercise.name,
                  targetSets: int.parse(d.sets.text),
                  targetReps: int.parse(d.reps.text),
                  targetWeightKg: d.exercise.isExternalLoad
                      ? double.parse(d.weight.text) /
                            (widget.imperial ? poundsPerKilogram : 1)
                      : 0,
                  restDuration: Duration(seconds: int.parse(d.rest.text)),
                  progressionIncrementKg: d.exercise.progressionIncrementKg,
                  isExternalLoad: d.exercise.isExternalLoad,
                ),
            ],
          ),
        );
      });
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save this routine. Check your values and retry.',
            ),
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
      title: Text(widget.editing ? 'Edit routine' : 'Create routine'),
    ),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Manual routines are free. Saving an edit creates a new version; completed workout snapshots stay unchanged.',
          ),
          TextFormField(
            controller: name,
            maxLength: 100,
            decoration: const InputDecoration(labelText: 'Routine name'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Enter a name.' : null,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Scheduled day'),
            subtitle: Text(trainingDate(context, date)),
            onTap: busy
                ? null
                : () async {
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(DateTime.now().year + 5),
                    );
                    if (selected != null && mounted) {
                      setState(() => date = selected);
                    }
                  },
          ),
          for (var i = 0; i < exercises.length; i++)
            Card(
              key: ValueKey(exercises[i].exercise.id),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercises[i].exercise.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Wrap(
                      children: [
                        IconButton(
                          tooltip: 'Move routine exercise ${i + 1} up',
                          onPressed: !busy && i > 0
                              ? () => setState(() {
                                  final e = exercises.removeAt(i);
                                  exercises.insert(i - 1, e);
                                })
                              : null,
                          icon: const Icon(Icons.arrow_upward),
                        ),
                        IconButton(
                          tooltip: 'Move routine exercise ${i + 1} down',
                          onPressed: !busy && i < exercises.length - 1
                              ? () => setState(() {
                                  final e = exercises.removeAt(i);
                                  exercises.insert(i + 1, e);
                                })
                              : null,
                          icon: const Icon(Icons.arrow_downward),
                        ),
                        IconButton(
                          tooltip: 'Remove routine exercise ${i + 1}',
                          onPressed: busy
                              ? null
                              : () => setState(
                                  () => exercises.removeAt(i).dispose(),
                                ),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                    TextFormField(
                      controller: exercises[i].sets,
                      decoration: const InputDecoration(labelText: 'Sets'),
                      keyboardType: TextInputType.number,
                      validator: (v) => _number(v, 1, 30),
                    ),
                    TextFormField(
                      controller: exercises[i].reps,
                      decoration: const InputDecoration(
                        labelText: 'Repetitions',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => _number(v, 1, 999),
                    ),
                    if (exercises[i].exercise.isExternalLoad)
                      TextFormField(
                        controller: exercises[i].weight,
                        decoration: InputDecoration(
                          labelText:
                              'Target weight (${widget.imperial ? 'lb' : 'kg'})',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) => _number(
                          v,
                          0,
                          widget.imperial ? 3300 : 1500,
                          whole: false,
                        ),
                      ),
                    TextFormField(
                      controller: exercises[i].rest,
                      decoration: const InputDecoration(
                        labelText: 'Rest (seconds)',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => _number(v, 0, 3600),
                    ),
                  ],
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: busy ? null : _add,
            icon: const Icon(Icons.add),
            label: const Text('Add exercises'),
          ),
          FilledButton(
            onPressed: busy || exercises.isEmpty ? null : _save,
            child: Text(busy ? 'Saving…' : 'Save routine'),
          ),
        ],
      ),
    ),
  );
}
