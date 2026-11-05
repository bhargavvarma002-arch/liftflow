import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/features/body/domain/body_measurement.dart';
import 'package:liftflow/features/settings/application/settings_providers.dart';
import 'package:liftflow/features/progress/presentation/widgets/training_trend_chart.dart';
import 'package:liftflow/features/workout/presentation/widgets/training_format.dart';
import 'package:uuid/uuid.dart';

final bodyMeasurementsProvider = StreamProvider<List<UserDocument>>((ref) {
  final store = ref.watch(accountDocumentsProvider);
  return store == null ? Stream.value([]) : store.watchAll('body');
});

class BodyMetricsScreen extends ConsumerStatefulWidget {
  const BodyMetricsScreen({super.key});
  @override
  ConsumerState<BodyMetricsScreen> createState() => _BodyMetricsScreenState();
}

class _BodyMetricsScreenState extends ConsumerState<BodyMetricsScreen> {
  final input = TextEditingController();
  late DateTime date = DateUtils.dateOnly(DateTime.now());
  bool imperial = false;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (busy) return;
    final store = ref.read(accountDocumentsProvider);
    if (store == null) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final value = double.tryParse(input.text.trim());
      if (value == null) throw const FormatException('Enter your weight.');
      final entry = BodyMeasurement(
        date: date,
        weightKg: value / (imperial ? poundsPerKilogram : 1),
      );
      if (date.isAfter(DateUtils.dateOnly(DateTime.now()))) {
        throw const FormatException('Choose today or an earlier date.');
      }
      final id = const Uuid().v5(
        Namespace.url.value,
        'liftflow:${store.userId}:body:${entry.dateKey}',
      );
      await store.put('body', id, entry.toJson());
      if (mounted) {
        input.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Weight saved on this device.')),
        );
      }
    } on FormatException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Could not save your measurement. Please retry.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _delete(UserDocument document) async {
    final store = ref.read(accountDocumentsProvider);
    if (store == null || store.userId != document.userId) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete measurement?'),
        content: const Text(
          'This entry will be removed from your weight history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await store.delete('body', document.id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not delete measurement. Please retry.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Body weight')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Optional, private weight history. One entry per calendar day; saving the same day updates that entry. These measurements are excluded from achievement cards and AI requests.',
        ),
        const SizedBox(height: 16),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('kg')),
            ButtonSegment(value: true, label: Text('lb')),
          ],
          selected: {imperial},
          onSelectionChanged: busy
              ? null
              : (v) => setState(() {
                  final value = double.tryParse(input.text);
                  final next = v.first;
                  if (value != null && value.isFinite && imperial != next) {
                    input.text =
                        (value *
                                (next
                                    ? poundsPerKilogram
                                    : 1 / poundsPerKilogram))
                            .toStringAsFixed(6);
                  }
                  imperial = next;
                }),
        ),
        TextField(
          controller: input,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Body weight (${imperial ? 'lb' : 'kg'})',
            errorText: error,
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Measurement date'),
          subtitle: Text(
            MaterialLocalizations.of(context).formatFullDate(date),
          ),
          trailing: const Icon(Icons.calendar_today),
          onTap: busy
              ? null
              : () async {
                  final selected = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (selected != null && mounted) {
                    setState(() => date = selected);
                  }
                },
        ),
        FilledButton(
          onPressed: busy ? null : _save,
          child: const Text('Save weight'),
        ),
        const SizedBox(height: 20),
        ref
            .watch(bodyMeasurementsProvider)
            .when(
              skipLoadingOnReload: false,
              skipLoadingOnRefresh: false,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => TextButton(
                onPressed: () => ref.invalidate(bodyMeasurementsProvider),
                child: const Text('Could not load measurements. Retry'),
              ),
              data: (docs) {
                final entries = [
                  for (final d in docs)
                    (d, BodyMeasurement.fromJson(d.payload)),
                ]..sort((a, b) => a.$2.date.compareTo(b.$2.date));
                if (entries.isEmpty) return const Text('No measurements yet.');
                return Column(
                  children: [
                    TrainingTrendChart(
                      values: [
                        for (final entry in entries)
                          TrendValue(
                            entry.$2.date,
                            entry.$2.weightKg *
                                (imperial ? poundsPerKilogram : 1),
                          ),
                      ],
                      unit: imperial ? 'lb' : 'kg',
                    ),
                    for (final entry in entries.reversed)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          trainingWeight(entry.$2.weightKg, imperial: imperial),
                        ),
                        subtitle: Text(
                          MaterialLocalizations.of(context)
                              .formatShortDate(entry.$2.date),
                        ),
                        onTap: busy
                            ? null
                            : () => setState(() {
                                date = entry.$2.date;
                                input.text =
                                    (entry.$2.weightKg *
                                            (imperial ? poundsPerKilogram : 1))
                                        .toStringAsFixed(3);
                              }),
                        trailing: IconButton(
                          tooltip: 'Delete measurement',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: busy ? null : () => _delete(entry.$1),
                        ),
                      ),
                  ],
                );
              },
            ),
      ],
    ),
  );
}
