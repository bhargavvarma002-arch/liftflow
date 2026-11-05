import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/sync/application/sync_controller.dart';
import 'package:liftflow/features/sync/data/sync_transport.dart';

class SyncScreen extends ConsumerStatefulWidget {
  const SyncScreen({super.key});
  @override
  ConsumerState<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends ConsumerState<SyncScreen> {
  bool resolving = false;
  Future<void> _resolve(DocumentConflict conflict, bool keepLocal) async {
    if (resolving) return;
    final owner = ref.read(authRepositoryProvider).currentUser?.id;
    final gateway = ref.read(syncTransportProvider);
    if (owner == null || gateway == null) return;
    setState(() => resolving = true);
    try {
      final cloud = await gateway.read(conflict.kind, conflict.id);
      if (!mounted ||
          ref.read(authRepositoryProvider).currentUser?.id != owner) {
        return;
      }
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            keepLocal
                ? 'Keep this device’s version?'
                : 'Use the cloud version?',
          ),
          content: Text(
            'Record: ${conflict.kind}. Cloud revision: ${cloud.revision}${cloud.deleted ? ' (deleted)' : ''}.\n\n${keepLocal ? 'Your local version will replace the cloud version after synchronization. Immutable plans and completed workouts cannot be reopened.' : 'This replaces the local record, including pending edits, with the cloud version. Export local data first if you need to keep a copy.'}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirm'),
            ),
          ],
        ),
      );
      if (yes != true ||
          !mounted ||
          ref.read(authRepositoryProvider).currentUser?.id != owner) {
        return;
      }
      await ref
          .read(syncControllerProvider.notifier)
          .resolve(
            conflict,
            keepLocal: keepLocal,
            expectedRemoteRevision: cloud.revision,
          );
    } on SyncConflict {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'The cloud record changed again. Review it and retry.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not resolve this record. Local data remains saved. Export before choosing a cloud version; immutable plans and completed workouts cannot be reopened.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => resolving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cloud synchronization')),
    body: ref
        .watch(syncControllerProvider)
        .when(
          skipLoadingOnReload: false,
          skipLoadingOnRefresh: false,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(syncControllerProvider),
              child: const Text('Could not check synchronization. Retry'),
            ),
          ),
          data: (state) => ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                state.configured
                    ? 'Your account’s cloud data'
                    : 'Cloud connection needed',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text(
                state.configured
                    ? 'Workouts, plans, custom exercises, settings and body measurements synchronize for this account. Connection failures keep local changes queued. Concurrent edits require a deliberate choice.'
                    : 'Add the Supabase project settings and apply the reviewed sync migration before cloud data can be used. Local data remains on this device.',
              ),
              const SizedBox(height: 16),
              Text(
                'Pending operations: ${ref.watch(pendingSyncCountProvider).asData?.value ?? '…'}',
              ),
              if (state.message != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(state.message!),
                ),
              FilledButton(
                onPressed: !state.configured || state.busy || resolving
                    ? null
                    : () => ref
                          .read(syncControllerProvider.notifier)
                          .synchronize(),
                child: Text(state.busy ? 'Checking…' : 'Sync now'),
              ),
              if (state.conflict != null) ...[
                const SizedBox(height: 24),
                Text(
                  'Review ${state.conflict!.kind} conflict',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                OutlinedButton(
                  onPressed: resolving || state.busy
                      ? null
                      : () => _resolve(state.conflict!, true),
                  child: const Text('Keep this device’s version'),
                ),
                OutlinedButton(
                  onPressed: resolving || state.busy
                      ? null
                      : () => _resolve(state.conflict!, false),
                  child: const Text('Use the cloud version'),
                ),
              ],
            ],
          ),
        ),
  );
}
