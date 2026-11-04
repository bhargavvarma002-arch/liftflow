import 'package:liftflow/core/data/local_account_status.dart';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OnboardingRecord {
  const OnboardingRecord({
    required this.draft,
    this.localRevision = 0,
    this.syncedLocalRevision = 0,
    this.remoteRevision = 0,
    this.completedAt,
  });
  final OnboardingDraft draft;
  final int localRevision;
  final int syncedLocalRevision;
  final int remoteRevision;
  final DateTime? completedAt;
  bool get pending => localRevision > syncedLocalRevision;
  bool get complete => completedAt != null && !pending && draft.isComplete;
  /// Eligibility already confirmed by a real server finalization. Later
  /// offline profile edits must not lock access to saved free workouts.
  bool get hasCompletedBefore => completedAt != null;
}

class RemoteOnboardingRecord {
  const RemoteOnboardingRecord({
    this.draft,
    this.revision = 0,
    this.completedAt,
  });
  final OnboardingDraft? draft;
  final int revision;
  final DateTime? completedAt;
}

class DraftConflict implements Exception {
  const DraftConflict();
  @override
  String toString() =>
      'Your answers changed on another device. Choose which draft to keep.';
}

abstract interface class OnboardingRemote {
  bool get isConfigured;
  Future<RemoteOnboardingRecord> load(String userId);
  Future<int> save(String userId, OnboardingDraft draft, int expectedRevision);
  Future<int> finalize(
    String userId,
    OnboardingDraft draft,
    int expectedRevision,
    String consentVersion,
  );
}

class SupabaseOnboardingRemote implements OnboardingRemote {
  SupabaseOnboardingRemote(this.client);
  final SupabaseClient? client;
  @override
  bool get isConfigured => client != null;

  SupabaseClient _forUser(String userId) {
    final connection = client;
    if (connection == null) throw StateError('Supabase is not configured.');
    if (connection.auth.currentUser?.id != userId) {
      throw StateError('Sign in again to save your answers.');
    }
    return connection;
  }

  String _tokenForUser(SupabaseClient connection, String userId) {
    final session = connection.auth.currentSession;
    if (session == null || session.user.id != userId) {
      throw StateError('Sign in again to save your answers.');
    }
    return session.accessToken;
  }

  @override
  Future<RemoteOnboardingRecord> load(String userId) async {
    final connection = _forUser(userId);
    final token = _tokenForUser(connection, userId);
    final row = await connection
        .from('onboarding_drafts')
        .select('payload,current_step,revision')
        .eq('user_id', userId)
        .setHeader('Authorization', 'Bearer $token')
        .maybeSingle();
    final profile = await connection
        .from('profiles')
        .select('completed_at,onboarding_revision')
        .eq('user_id', userId)
        .setHeader('Authorization', 'Bearer $token')
        .maybeSingle();
    return RemoteOnboardingRecord(
      draft: row == null
          ? null
          : OnboardingDraft.fromJson({
              ...Map<String, dynamic>.from(row['payload'] as Map),
              'step': row['current_step'],
            }),
      revision: (row?['revision'] as num?)?.toInt() ?? 0,
      completedAt:
          row != null && profile?['onboarding_revision'] == row['revision']
          ? DateTime.tryParse(profile?['completed_at'] as String? ?? '')
          : null,
    );
  }

  Future<int> _call(
    String userId,
    String function,
    Map<String, dynamic> params,
  ) async {
    try {
      final connection = _forUser(userId);
      final token = _tokenForUser(connection, userId);
      return ((await connection
                  .rpc(function, params: params)
                  .setHeader('Authorization', 'Bearer $token'))
              as num)
          .toInt();
    } on PostgrestException catch (error) {
      if (error.code == '40001' ||
          error.message.toLowerCase().contains('conflict')) {
        throw const DraftConflict();
      }
      rethrow;
    }
  }

  @override
  Future<int> save(
    String userId,
    OnboardingDraft draft,
    int expectedRevision,
  ) => _call(userId, 'save_onboarding_draft', {
    'p_payload': draft.toJson(),
    'p_step': draft.step,
    'p_expected_revision': expectedRevision,
  });

  @override
  Future<int> finalize(
    String userId,
    OnboardingDraft draft,
    int expectedRevision,
    String consentVersion,
  ) => _call(userId, 'finalize_onboarding', {
    'p_payload': draft.toJson(),
    'p_expected_revision': expectedRevision,
    'p_consent_version': consentVersion,
  });
}

/// Adds account-scoped drafts alongside Phase 2 tables. Never claims, deletes,
/// uploads or reassigns the existing device-only workout/session/outbox rows.
class OnboardingRepository {
  OnboardingRepository(this.database, this.remote);
  final AppDatabase database;
  final OnboardingRemote remote;

  Future<OnboardingRecord?> readLocal(String userId) async {
    final row = await (database.select(
      database.localOnboardingDrafts,
    )..where((table) => table.userId.equals(userId))).getSingleOrNull();
    if (row == null) return null;
    return OnboardingRecord(
      draft: OnboardingDraft.fromJson({
        ...jsonDecode(row.payloadJson) as Map<String, dynamic>,
        'step': row.step,
      }),
      localRevision: row.localRevision,
      syncedLocalRevision: row.syncedLocalRevision,
      remoteRevision: row.remoteRevision,
      completedAt: row.completedAt,
    );
  }

  Future<OnboardingRecord> saveLocal(String userId, OnboardingDraft draft) =>
      database.transaction(() async {
        final current = await readLocal(userId);
        final record = OnboardingRecord(
          draft: draft,
          localRevision: (current?.localRevision ?? 0) + 1,
          syncedLocalRevision: current?.syncedLocalRevision ?? 0,
          remoteRevision: current?.remoteRevision ?? 0,
          completedAt: current?.completedAt,
        );
        await _write(userId, record);
        return record;
      });

  Future<void> _write(String userId, OnboardingRecord record) async {
    await ensureLocalAccountActive(database,userId);
    await database
        .into(database.localOnboardingDrafts)
        .insertOnConflictUpdate(
          LocalOnboardingDraftsCompanion.insert(
            userId: userId,
            payloadJson: jsonEncode(record.draft.toJson()),
            step: Value(record.draft.step),
            localRevision: Value(record.localRevision),
            syncedLocalRevision: Value(record.syncedLocalRevision),
            remoteRevision: Value(record.remoteRevision),
            completedAt: Value(record.completedAt),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }

  Future<OnboardingRecord> refresh(String userId) async {
    final cloud = await remote
        .load(userId)
        .timeout(const Duration(seconds: 15));
    final local = await readLocal(userId);
    if (local != null && cloud.revision < local.remoteRevision) return local;
    if (local != null && local.pending) {
      if (cloud.revision != local.remoteRevision) throw const DraftConflict();
      return local;
    }
    if (cloud.draft == null) {
      return local ?? OnboardingRecord(draft: OnboardingDraft());
    }
    return _import(userId, cloud, expectedLocalRevision: local?.localRevision);
  }

  Future<OnboardingRecord> _import(
    String userId,
    RemoteOnboardingRecord cloud, {
    int? expectedLocalRevision,
  }) => database.transaction(() async {
    final latest = await readLocal(userId);
    if (latest != null && cloud.revision < latest.remoteRevision) return latest;
    if (latest?.localRevision != expectedLocalRevision) {
      throw const DraftConflict();
    }
    final revision = (latest?.localRevision ?? 0) + 1;
    final record = OnboardingRecord(
      draft: cloud.draft ?? OnboardingDraft(),
      localRevision: revision,
      syncedLocalRevision: revision,
      remoteRevision: cloud.revision,
      completedAt: cloud.completedAt ?? latest?.completedAt,
    );
    await _write(userId, record);
    return record;
  });

  Future<OnboardingRecord> sync(
    String userId,
    OnboardingRecord snapshot,
  ) async {
    final revision = await remote
        .save(userId, snapshot.draft, snapshot.remoteRevision)
        .timeout(const Duration(seconds: 15));
    return database.transaction(() async {
      final latest = await readLocal(userId) ?? snapshot;
      if (latest.remoteRevision > revision) return latest;
      if (latest.remoteRevision != snapshot.remoteRevision &&
          latest.remoteRevision != revision) {
        throw const DraftConflict();
      }
      final record = OnboardingRecord(
        draft: latest.draft,
        localRevision: latest.localRevision,
        syncedLocalRevision: latest.syncedLocalRevision > snapshot.localRevision
            ? latest.syncedLocalRevision
            : snapshot.localRevision,
        remoteRevision: revision,
        completedAt: latest.completedAt,
      );
      await _write(userId, record);
      return record;
    });
  }

  Future<OnboardingRecord> resolveConflict(
    String userId, {
    required bool keepLocal,
  }) async {
    final local = await readLocal(userId);
    final cloud = await remote.load(userId);
    if (!keepLocal) {
      return _import(
        userId,
        cloud,
        expectedLocalRevision: local?.localRevision,
      );
    }
    if (local == null) return _import(userId, cloud);
    final record = OnboardingRecord(
      draft: local.draft,
      localRevision: local.localRevision,
      syncedLocalRevision: local.syncedLocalRevision,
      remoteRevision: cloud.revision,
      completedAt: local.completedAt,
    );
    await database.transaction(() async {
      final latest = await readLocal(userId);
      if (latest?.localRevision != local.localRevision) {
        throw const DraftConflict();
      }
      await _write(userId, record);
    });
    return sync(userId, record);
  }

  Future<OnboardingRecord> complete(
    String userId,
    String consentVersion,
  ) async {
    final record = await readLocal(userId);
    if (record == null || record.draft.validate().isNotEmpty) {
      throw StateError('Complete and review all required answers first.');
    }
    final revision = await remote
        .finalize(userId, record.draft, record.remoteRevision, consentVersion)
        .timeout(const Duration(seconds: 15));
    // Only a successful authenticated server finalization marks onboarding done.
    final cloud = await remote.load(userId);
    if (cloud.completedAt == null || cloud.revision != revision) {
      throw const DraftConflict();
    }
    return _import(userId, cloud, expectedLocalRevision: record.localRevision);
  }
}
