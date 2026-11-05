import 'package:flutter/material.dart';
import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/presentation/widgets/training_format.dart';

class EditedSet {
  const EditedSet(this.weightKg, this.reps, this.type, this.rpe, this.rir);
  final double weightKg;
  final int reps;
  final WorkoutSetType type;
  final double? rpe;
  final double? rir;
}

Future<EditedSet?> showSetEditor(
  BuildContext context,
  LoggedSet set, {
  bool imperial = false,
  String? userId,
}) => showDialog<EditedSet>(
  context: context,
  builder: (_) {
    final editor = _SetEditor(set: set, imperial: imperial);
    return userId == null
        ? editor
        : AccountBoundScreen(userId: userId, child: editor);
  },
);

class _SetEditor extends StatefulWidget {
  const _SetEditor({required this.set, required this.imperial});
  final LoggedSet set;
  final bool imperial;
  @override
  State<_SetEditor> createState() => _SetEditorState();
}

class _SetEditorState extends State<_SetEditor> {
  final _form = GlobalKey<FormState>();
  late final _weight = TextEditingController(
    text: (widget.set.weightKg * (widget.imperial ? poundsPerKilogram : 1))
        .toStringAsFixed(2),
  );
  late final _reps = TextEditingController(text: '${widget.set.reps}');
  late final _rpe = TextEditingController(
    text: widget.set.rpe?.toString() ?? '',
  );
  late final _rir = TextEditingController(
    text: widget.set.rir?.toString() ?? '',
  );
  late WorkoutSetType _type = widget.set.setType;
  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    _rpe.dispose();
    _rir.dispose();
    super.dispose();
  }

  String? _number(
    String? value,
    double min,
    double max, {
    bool optional = false,
    bool whole = false,
  }) {
    if (optional && (value ?? '').trim().isEmpty) return null;
    final n = double.tryParse(value ?? '');
    return n == null ||
            !n.isFinite ||
            n < min ||
            n > max ||
            (whole && n != n.truncateToDouble())
        ? 'Enter ${whole ? 'a whole number ' : ''}from $min to $max.'
        : null;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit saved set'),
    content: SingleChildScrollView(
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _weight,
              decoration: InputDecoration(
                labelText: 'Weight (${widget.imperial ? 'lb' : 'kg'})',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) => _number(v, 0, widget.imperial ? 2202 : 999),
            ),
            TextFormField(
              controller: _reps,
              decoration: const InputDecoration(labelText: 'Repetitions'),
              keyboardType: TextInputType.number,
              validator: (v) => _number(v, 1, 999, whole: true),
            ),
            DropdownButtonFormField<WorkoutSetType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Set type'),
              items: [
                for (final type in WorkoutSetType.values)
                  DropdownMenuItem(
                    value: type,
                    child: Text(setTypeLabel(type)),
                  ),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
            TextFormField(
              controller: _rpe,
              decoration: const InputDecoration(
                labelText: 'RPE (optional, 1–10)',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) => _number(v, 1, 10, optional: true),
            ),
            TextFormField(
              controller: _rir,
              decoration: const InputDecoration(
                labelText: 'Reps in reserve (optional, 0–10)',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) => _number(v, 0, 10, optional: true),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_form.currentState!.validate()) return;
          Navigator.pop(
            context,
            EditedSet(
              double.parse(_weight.text) /
                  (widget.imperial ? poundsPerKilogram : 1),
              int.parse(_reps.text),
              _type,
              double.tryParse(_rpe.text),
              double.tryParse(_rir.text),
            ),
          );
        },
        child: const Text('Save set'),
      ),
    ],
  );
}

String setTypeLabel(WorkoutSetType type) => switch (type) {
  WorkoutSetType.warmUp => 'Warm-up',
  WorkoutSetType.working => 'Working',
  WorkoutSetType.drop => 'Drop',
  WorkoutSetType.failure => 'Failure',
  WorkoutSetType.assisted => 'Assisted',
};
