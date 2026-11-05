import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/core/data/local_account_status.dart';
import 'package:liftflow/core/database/app_database.dart' hide UserDocument;
import 'package:liftflow/features/sync/data/sync_transport.dart';

typedef SyncProjection = Future<void> Function(
  RemoteSyncRecord record, {
  required bool explicitChoice,
});

class DocumentSyncService {
  DocumentSyncService({
    required this.documents,
    required this.transport,
    required this.project,
    required this.isCurrent,
  });
  final UserDocumentStore documents;
  final SyncTransport transport;
  final SyncProjection project;
  final bool Function() isCurrent;
  Future<void>? _work;
  AppDatabase get db => documents.database;
  void _check() {
    if (!isCurrent()) throw const StaleSyncSession();
  }

  Future<void> run() {
    if (_work != null) return _work!;
    final work = _run();
    _work = work;
    return work.whenComplete(() {
      if (identical(_work, work)) _work = null;
    });
  }

  Future<void> _run() async {
    _check();
    await ensureLocalAccountActive(db, documents.userId);
    // The CAS base is persisted before sending. A lost response replays exactly
    // the same operation ID, payload and base after a process restart.
    final operations =
        await (db.select(db.syncOutboxEntries)
              ..where(
                (t) =>
                    t.userId.equals(documents.userId) &
                    t.status.isIn(['pending', 'failed']) &
                    (t.nextAttemptAt.isNull() |
                        t.nextAttemptAt.isSmallerOrEqualValue(DateTime.now())),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.createdAt),
                (t) => OrderingTerm.asc(t.entityRevision),
              ])
              ..limit(100))
            .get();
    for (final captured in operations) {
      _check();
      final operation =
          await (db.select(db.syncOutboxEntries)..where(
                (t) =>
                    t.operationId.equals(captured.operationId) &
                    t.userId.equals(documents.userId),
              ))
              .getSingle();
      if (operation.status == 'synced') continue;
      final blocked =
          await (db.select(db.syncOutboxEntries)..where(
                (t) =>
                    t.userId.equals(documents.userId) &
                    t.entityType.equals(operation.entityType) &
                    t.entityId.equals(operation.entityId) &
                    t.entityRevision.isSmallerThanValue(
                      operation.entityRevision,
                    ) &
                    t.status.equals('synced').not(),
              ))
              .get();
      if (blocked.isNotEmpty) continue;
      if (!UserDocumentStore.kinds.contains(operation.entityType)) {
        throw const FormatException('Unsupported sync operation.');
      }
      final doc = await documents.get(operation.entityType, operation.entityId);
      if (doc == null) throw StateError('Missing local sync document.');
      final base = operation.baseRemoteRevision ?? doc.remoteRevision;
      if (operation.baseRemoteRevision == null) {
        await (db.update(db.syncOutboxEntries)..where(
              (t) =>
                  t.operationId.equals(operation.operationId) &
                  t.userId.equals(documents.userId),
            ))
            .write(SyncOutboxEntriesCompanion(baseRemoteRevision: Value(base)));
      }
      try {
        final revision = await transport.push(
          operationId: operation.operationId,
          kind: operation.entityType,
          id: operation.entityId,
          baseRevision: base,
          payload: Map<String, dynamic>.from(
            jsonDecode(operation.payloadJson) as Map,
          ),
          deleted: operation.operationKind == 'delete',
        );
        _check();
        await documents.acknowledge(operation.operationId, revision);
      } on StaleSyncSession {
        rethrow;
      } on SyncConflict {
        _check();
        await (db.update(db.syncOutboxEntries)..where(
              (t) =>
                  t.operationId.equals(operation.operationId) &
                  t.userId.equals(documents.userId),
            ))
            .write(
              const SyncOutboxEntriesCompanion(
                status: Value('conflict'),
                lastError: Value(
                  'Choose a version before syncing this record.',
                ),
              ),
            );
        throw DocumentConflict(operation.entityType, operation.entityId);
      } catch (_) {
        _check();
        final delay = Duration(
          seconds: math.min(
            300,
            5 * math.pow(2, math.min(operation.retryCount, 6)).toInt(),
          ),
        );
        await (db.update(db.syncOutboxEntries)..where(
              (t) =>
                  t.operationId.equals(operation.operationId) &
                  t.userId.equals(documents.userId),
            ))
            .write(
              SyncOutboxEntriesCompanion(
                status: const Value('failed'),
                retryCount: Value(operation.retryCount + 1),
                lastError: const Value(
                  'Connection or server validation failed.',
                ),
                nextAttemptAt: Value(DateTime.now().add(delay)),
              ),
            );
        rethrow;
      }
    }
    final unresolved =
        await (db.select(db.syncOutboxEntries)
              ..where(
                (t) =>
                    t.userId.equals(documents.userId) &
                    t.status.equals('synced').not(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (unresolved != null) {
      if (unresolved.status == 'conflict') {
        throw DocumentConflict(unresolved.entityType, unresolved.entityId);
      }
      return; // Finish/replay durable local operations before pulling projections.
    }
    var state = await (db.select(
      db.localSyncStates,
    )..where((t) => t.userId.equals(documents.userId))).getSingleOrNull();
    var cursor = state?.cursor ?? 0;
    for (var page = 0; page < 50; page++) {
      _check();
      final records = await transport.pull(cursor);
      _check();
      if (records.isEmpty) return;
      for (final record in records) {
        if (record.cursor <= cursor ||
            record.revision < 1 ||
            !UserDocumentStore.kinds.contains(record.kind)) {
          throw const FormatException('Invalid remote cursor.');
        }
        await db.transaction(() async {
          _check();
          await ensureLocalAccountActive(db, documents.userId);
          final local = await documents.get(record.kind, record.id);
          if (local == null || record.revision > local.remoteRevision) {
            await documents.applyRemote(
              kind: record.kind,
              id: record.id,
              payload: record.payload,
              revision: record.revision,
              deleted: record.deleted,
            );
            await project(record, explicitChoice: false);
          }
          state = await (db.select(
            db.localSyncStates,
          )..where((t) => t.userId.equals(documents.userId))).getSingleOrNull();
          await db
              .into(db.localSyncStates)
              .insertOnConflictUpdate(
                LocalSyncStatesCompanion.insert(
                  userId: documents.userId,
                  cursor: Value(math.max(record.cursor, state?.cursor ?? 0)),
                  blocked: Value(state?.blocked ?? false),
                ),
              );
        });
        cursor = record.cursor;
      }
      if (records.length < 100) return;
    }
  }

  Future<void> resolve(
    String kind,
    String id, {
    required bool keepLocal,
    required int expectedRemoteRevision,
  }) async {
    if (_work != null) await _work;
    _check();
    final record = await transport.read(kind, id);
    _check();
    if (record.revision != expectedRemoteRevision) throw const SyncConflict();
    // Immutable plans and completed workouts must not be re-opened by force.
    final local = await documents.get(kind, id);
    if (keepLocal &&
        (kind == 'plan' ||
            (kind == 'workout' &&
                ['completed', 'abandoned'].contains(record.payload['status']) &&
                local?.payload['status'] == 'active'))) {
      throw StateError(
        'This choice cannot modify an immutable plan or reopen a completed cloud workout. Export local data before choosing the cloud version.',
      );
    }
    await db.transaction(() async {
      _check();
      if (keepLocal) {
        await documents.keepLocalAfterConflict(kind, id, record.revision);
      } else {
        await documents.useRemoteAfterConflict(
          kind: kind,
          id: id,
          payload: record.payload,
          revision: record.revision,
          deleted: record.deleted,
        );
        await project(record, explicitChoice: true);
      }
    });
  }
}
