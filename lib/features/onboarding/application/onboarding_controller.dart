import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/onboarding/data/onboarding_repository.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);
final onboardingRemoteProvider = Provider<OnboardingRemote>(
  (ref) => SupabaseOnboardingRemote(ref.watch(supabaseClientProvider)),
);
final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(onboardingRemoteProvider),
  ),
);

class OnboardingState {
  const OnboardingState({
    required this.record,
    this.saving = false,
    this.syncing = false,
    this.error,
    this.conflict = false,
  });
  final OnboardingRecord record;
  final bool saving;
  final bool syncing;
  final String? error;
  final bool conflict;
}

final onboardingControllerProvider =
    AsyncNotifierProvider<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

class OnboardingController extends AsyncNotifier<OnboardingState> {
  Future<void> _saveQueue = Future.value();
  Future<void>? _syncWork;
  int _generation = 0;
  int _edit = 0;
  String? _userId;

  OnboardingRepository get _repository =>
      ref.read(onboardingRepositoryProvider);
  bool _current(int generation, String id) =>
      ref.mounted &&
      generation == _generation &&
      _userId == id &&
      ref.read(authRepositoryProvider).currentUser?.id == id;

  @override
  Future<OnboardingState> build() async {
    // Token refresh/recovery events matter to access routing, but the wizard
    // should only reload when the account identity actually changes.
    final userId = ref.watch(
      authUserProvider.select((value) => value.asData?.value?.id),
    );
    final generation = ++_generation;
    _userId = userId;
    _syncWork = null;
    if (userId == null) {
      return OnboardingState(
        record: OnboardingRecord(draft: OnboardingDraft()),
      );
    }
    final repository = ref.watch(onboardingRepositoryProvider);
    await repository.readLocal(userId);
    try {
      final record = await repository.refresh(userId);
      if (_current(generation, userId) && record.pending) {
        // A later input/retry can send pending changes. Loading never silently
        // overwrites local answers with a newer draft from another device.
        return OnboardingState(
          record: record,
          error: 'Answers saved on this device. Tap retry to sync.',
        );
      }
      return OnboardingState(record: record);
    } catch (error) {
      if (!_current(generation, userId)) {
        return OnboardingState(
          record: OnboardingRecord(draft: OnboardingDraft()),
        );
      }
      // A queued device save can finish while the cloud request is in flight.
      // Never restore the earlier pre-request snapshot over those answers.
      final latest = await repository.readLocal(userId);
      if (!_current(generation, userId)) {
        return OnboardingState(
          record: OnboardingRecord(draft: OnboardingDraft()),
        );
      }
      return OnboardingState(
        record: latest ?? OnboardingRecord(draft: OnboardingDraft()),
        conflict: error is DraftConflict,
        error: error is DraftConflict ? error.toString() : 'Cloud sync is unavailable. Your edits can still be saved on this device.',
      );
    }
  }

  Future<void> save(OnboardingDraft draft, {bool synchronize = true}) async {
    final id = _userId;
    final current = state.asData?.value;
    if (id == null || current == null || !_current(_generation, id)) return;
    final generation = _generation;
    final edit = ++_edit;
    state = AsyncData(
      OnboardingState(
        record: OnboardingRecord(
          draft: draft,
          localRevision: current.record.localRevision,
          syncedLocalRevision: current.record.syncedLocalRevision,
          remoteRevision: current.record.remoteRevision,
          completedAt: current.record.completedAt,
        ),
        // Ordinary input saves must not disable a focused text field. The
        // widget serializes its writes and guards navigation while they run.
        saving: false,
        syncing: current.syncing,
        conflict: current.conflict,
        error: current.error,
      ),
    );
    final operation = _saveQueue.then((_) => _repository.saveLocal(id, draft));
    _saveQueue = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    try {
      final record = await operation;
      if (!_current(generation, id) || edit != _edit) return;
      state = AsyncData(
        OnboardingState(
          record: record,
          conflict: current.conflict,
          error: current.error,
        ),
      );
      if (synchronize && !current.conflict) unawaited(_sync());
    } catch (_) {
      if (_current(generation, id) && edit == _edit) {
        state = AsyncData(
          OnboardingState(
            record: state.requireValue.record,
            error: 'Could not save these answers on this device. Please retry.',
          ),
        );
      }
      rethrow;
    }
  }

  Future<void> _sync() {
    if (_syncWork != null) return _syncWork!;
    final work = _runSync();
    _syncWork = work;
    return work.whenComplete(() {
      if (identical(_syncWork, work)) _syncWork = null;
    });
  }

  Future<void> _runSync() async {
    final id = _userId;
    if (id == null || !_current(_generation, id)) return;
    final generation = _generation;
    while (_current(generation, id)) {
      await _saveQueue;
      if (!_current(generation, id)) return;
      OnboardingRecord? record;
      try {
        record = await _repository.readLocal(id);
      } catch (_) {
        if (_current(generation, id)) {
          state = AsyncData(
            OnboardingState(
              record: state.requireValue.record,
              error: 'Could not read saved answers. Please retry.',
            ),
          );
        }
        return;
      }
      if (!_current(generation, id)) return;
      if (record == null || !record.pending) return;
      final edit = _edit;
      state = AsyncData(OnboardingState(record: record, syncing: true));
      try {
        final result = await _repository.sync(id, record);
        if (!_current(generation, id)) return;
        if (edit == _edit) state = AsyncData(OnboardingState(record: result));
      } catch (error) {
        if (_current(generation, id)) {
          state = AsyncData(
            OnboardingState(
              record: state.requireValue.record,
              conflict: error is DraftConflict,
              error: error is DraftConflict ? error.toString() : 'Saved on this device. Cloud sync could not finish. Retry when connected.',
            ),
          );
        }
        return;
      }
    }
  }

  Future<void> retry({bool? keepLocal}) async {
    final id = _userId;
    if (id == null) return;
    final generation = _generation;
    if (keepLocal == null) {
      final previous = state.requireValue;
      state = AsyncData(
        OnboardingState(record: previous.record, syncing: true),
      );
      try {
        final record = await _repository.refresh(id);
        if (_current(generation, id)) {
          state = AsyncData(OnboardingState(record: record));
          if (record.pending) await _sync();
        }
      } catch (error) {
        if (_current(generation, id)) {
          state = AsyncData(
            OnboardingState(
              record: state.requireValue.record,
              conflict: error is DraftConflict,
              error: error is DraftConflict ? error.toString() : 'Cloud sync is unavailable. Your answers remain on this device.',
            ),
          );
        }
      }
      return;
    }
    final previous = state.requireValue;
    state = AsyncData(OnboardingState(record: previous.record, saving: true));
    try {
      final record = await _repository.resolveConflict(
        id,
        keepLocal: keepLocal,
      );
      if (_current(generation, id)) {
        state = AsyncData(OnboardingState(record: record));
      }
    } catch (error) {
      if (_current(generation, id)) {
        state = AsyncData(
          OnboardingState(
            record: previous.record,
            conflict: error is DraftConflict,
            error: 'Your answers are safe on this device. Try syncing again.',
          ),
        );
      }
    }
  }

  Future<void> complete(OnboardingDraft draft) async {
    final id = _userId;
    if (id == null || state.asData?.value.saving == true) return;
    final generation = _generation;
    await save(draft, synchronize: false);
    await _syncWork;
    if (!_current(generation, id)) return;
    state = AsyncData(
      OnboardingState(record: state.requireValue.record, saving: true),
    );
    try {
      final record = await _repository.complete(id, AppConfig.consentVersion);
      if (_current(generation, id)) {
        state = AsyncData(OnboardingState(record: record));
      }
    } catch (error) {
      if (_current(generation, id)) {
        state = AsyncData(
          OnboardingState(
            record: state.requireValue.record,
            conflict: error is DraftConflict,
            error: error is DraftConflict ? error.toString() : 'Your answers are saved on this device. Connect and retry to finish saving your profile.',
          ),
        );
      }
    }
  }
}
