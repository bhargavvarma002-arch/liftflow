import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/export/domain/workout_export.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:share_plus/share_plus.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});
  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  bool busy = false;
  Future<void> _share({
    required bool csv,
    required BuildContext buttonContext,
  }) async {
    if (busy) return;
    final userId = ref.read(authRepositoryProvider).currentUser?.id;
    final store = ref.read(driftWorkoutStoreProvider);
    if (userId == null || store.userId != userId) return;
    final database = ref.read(appDatabaseProvider);
    final profiles = ref.read(onboardingRepositoryProvider);
    final render = buttonContext.findRenderObject();
    final rect = render is RenderBox
        ? render.localToGlobal(Offset.zero) & render.size
        : null;
    setState(() => busy = true);
    try {
      final workoutData = await store.exportData();
      final profile = await profiles.readLocal(userId);
      final documents = UserDocumentStore(database: database, userId: userId);
      final payload = <String, dynamic>{
        'format_version': 1,
        'exported_at_utc': DateTime.now().toUtc().toIso8601String(),
        'profile': profile?.draft.toJson(),
        ...workoutData,
        for (final kind in ['custom_exercise', 'program', 'settings', 'body'])
          kind: [for (final item in await documents.all(kind)) item.payload],
      };
      if (!mounted ||
          ref.read(authRepositoryProvider).currentUser?.id != userId) {
        return;
      }
      final name = csv ? 'liftflow-workouts.csv' : 'liftflow-data.json';
      final content = csv
          ? encodeWorkoutCsv(payload)
          : encodeWorkoutJson(payload);
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              Uint8List.fromList(utf8.encode(content)),
              mimeType: csv ? 'text/csv' : 'application/json',
            ),
          ],
          fileNameOverrides: [name],
          sharePositionOrigin: rect,
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not prepare the export. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Export data')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Export the information stored on this device. The JSON file includes your profile, workout snapshots and locally saved preferences. CSV contains workout sets.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Your export may contain personal information and workout notes. Choose where to share or save it.',
        ),
        const SizedBox(height: 24),
        Builder(
          builder: (context) => FilledButton(
            onPressed: busy
                ? null
                : () => _share(csv: false, buttonContext: context),
            child: const Text('Share JSON export'),
          ),
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (context) => OutlinedButton(
            onPressed: busy
                ? null
                : () => _share(csv: true, buttonContext: context),
            child: const Text('Share workout CSV'),
          ),
        ),
      ],
    ),
  );
}
