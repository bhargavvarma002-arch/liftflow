import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/sync/data/document_sync_service.dart';
import 'package:liftflow/features/sync/data/sync_transport.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';

final syncTransportProvider = Provider<SyncTransport?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final owner = ref.watch(authUserProvider).asData?.value?.id;
  return client == null || owner == null
      ? null
      : SupabaseSyncTransport(client, owner);
});

class SyncUiState {
  const SyncUiState({
    this.configured = false,
    this.busy = false,
    this.message,
    this.conflict,
    this.epoch = 0,
  });
  final bool configured;
  final bool busy;
  final String? message;
  final DocumentConflict? conflict;
  final int epoch;
}

final syncControllerProvider =
    AsyncNotifierProvider<SyncController, SyncUiState>(SyncController.new);
final pendingSyncCountProvider = StreamProvider<int>((ref) {
  final store = ref.watch(driftWorkoutStoreProvider);
  if (store.userId == null) return Stream.value(0);
  return (store.database.select(store.database.syncOutboxEntries)..where(
        (t) => t.userId.equals(store.userId!) & t.status.equals('synced').not(),
      ))
      .watch()
      .map((rows) => rows.length);
});

class SyncController extends AsyncNotifier<SyncUiState> {
  DocumentSyncService? _service;
  int _generation = 0;
  int _epoch = 0;
  @override
  Future<SyncUiState> build() async {
    final generation = ++_generation;
    final owner = ref.watch(authUserProvider).asData?.value?.id;
    final transport = ref.watch(syncTransportProvider);
    _service = null;
    if (owner == null || transport == null) return const SyncUiState();
    final store = ref.watch(driftWorkoutStoreProvider);
    if (store.userId != owner) {
      return const SyncUiState();
    }
    bool current() =>
        ref.mounted &&
        _generation == generation &&
        ref.read(authRepositoryProvider).currentUser?.id == owner;
    final service = DocumentSyncService(
      documents: UserDocumentStore(database: store.database, userId: owner),
      transport: transport,
      project: (record, {required explicitChoice}) async {
        await store.projectRemote(record, explicitChoice: explicitChoice);
        if (record.kind == 'workout' || record.kind == 'plan') _epoch++;
      },
      isCurrent: current,
    );
    _service = service;
    final timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (current()) unawaited(synchronize());
    });
    ref.onDispose(timer.cancel);
    return _perform(service);
  }

  Future<SyncUiState> _perform(DocumentSyncService service) async {
    try {
      final onboarding = ref.read(onboardingControllerProvider).asData?.value;
      if (onboarding != null &&
          onboarding.record.pending &&
          !onboarding.conflict &&
          !onboarding.syncing) {
        await ref.read(onboardingControllerProvider.notifier).retry();
      }
      await service.run();
      return SyncUiState(
        configured: true,
        epoch: _epoch,
        message: 'Cloud check completed. Pending changes retry automatically.',
      );
    } on DocumentConflict catch (e) {
      return SyncUiState(
        configured: true,
        epoch: _epoch,
        conflict: e,
        message: 'Changes from another device need your review. Local data has been preserved.',
      );
    } on StaleSyncSession {
      return SyncUiState(epoch: _epoch);
    } catch (_) {
      return SyncUiState(
        configured: true,
        epoch: _epoch,
        message: 'Cloud sync is unavailable. Your local data remains usable; we will retry.',
      );
    }
  }

  Future<void> synchronize() async {
    final service = _service;
    final generation = _generation;
    if (service == null || state.asData?.value.busy == true) return;
    state = AsyncData(SyncUiState(configured: true, busy: true, epoch: _epoch));
    final result = await _perform(service);
    if (ref.mounted && generation == _generation) state = AsyncData(result);
  }

  Future<void> resolve(
    DocumentConflict conflict, {
    required bool keepLocal,
    required int expectedRemoteRevision,
  }) async {
    final service = _service;
    final generation = _generation;
    if (service == null) throw const StaleSyncSession();
    await service.resolve(
      conflict.kind,
      conflict.id,
      keepLocal: keepLocal,
      expectedRemoteRevision: expectedRemoteRevision,
    );
    if (ref.mounted && generation == _generation) await synchronize();
  }
}
