import 'package:liftflow/core/data/local_account_status.dart';

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:liftflow/core/database/app_database.dart' hide UserDocument;
import 'package:uuid/uuid.dart';

class UserDocument {
  const UserDocument({
    required this.userId,
    required this.kind,
    required this.id,
    required this.payload,
    required this.revision,
    required this.remoteRevision,
    required this.deleted,
    required this.pending,
  });
  final String userId;
  final String kind;
  final String id;
  final Map<String, dynamic> payload;
  final int revision;
  final int remoteRevision;
  final bool deleted;
  final bool pending;
}

class DocumentConflict implements Exception {
  const DocumentConflict(this.kind, this.id);
  final String kind;
  final String id;
  @override
  String toString() =>
      'This $kind has newer local changes. Choose which version to keep.';
}

/// Account-scoped document projections share the workout database and durable
/// outbox. Every local mutation and its sync operation commit together.
class UserDocumentStore {
  UserDocumentStore({required this.database, required this.userId}) {
    if (userId.isEmpty) {
      throw ArgumentError('An authenticated user ID is required.');
    }
  }
  final AppDatabase database;
  final String userId;
  static const kinds = {
    'workout',
    'plan',
    'program',
    'settings',
    'body',
    'custom_exercise',
  };

  Future<UserDocument?> get(String kind, String id) async {
    final row =
        await (database.select(database.userDocuments)..where(
              (t) =>
                  t.userId.equals(userId) &
                  t.kind.equals(kind) &
                  t.id.equals(id),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    return UserDocument(
      userId: row.userId,
      kind: row.kind,
      id: row.id,
      payload: Map<String, dynamic>.from(jsonDecode(row.payloadJson) as Map),
      revision: row.revision,
      remoteRevision: row.remoteRevision,
      deleted: row.deleted,
      pending: row.revision > row.syncedRevision,
    );
  }

  Future<List<UserDocument>> all(String kind) async => _readKind(kind);

  Future<List<UserDocument>> _readKind(String kind) async {
    final rows =
        await (database.select(database.userDocuments)
              ..where(
                (t) =>
                    t.userId.equals(userId) &
                    t.kind.equals(kind) &
                    t.deleted.equals(false),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
            .get();
    return [
      for (final row in rows)
        UserDocument(
          userId: row.userId,
          kind: row.kind,
          id: row.id,
          payload: Map<String, dynamic>.from(
            jsonDecode(row.payloadJson) as Map,
          ),
          revision: row.revision,
          remoteRevision: row.remoteRevision,
          deleted: row.deleted,
          pending: row.revision > row.syncedRevision,
        ),
    ];
  }

  Stream<List<UserDocument>> watchAll(String kind) =>
      (database.select(database.userDocuments)
            ..where((t) => t.userId.equals(userId) & t.kind.equals(kind)))
          .watch()
          .asyncMap((_) => _readKind(kind));

  Future<UserDocument> put(
    String kind,
    String id,
    Map<String, dynamic> payload,
  ) => _write(kind, id, payload, false);

  Future<void> delete(String kind, String id) async {
    final existing = await get(kind, id);
    if (existing == null || existing.deleted) return;
    await _write(kind, id, existing.payload, true);
  }

  Future<UserDocument> _write(
    String kind,
    String id,
    Map<String, dynamic> payload,
    bool deleted,
  ) async {
    if (!kinds.contains(kind) || id.isEmpty) {
      throw ArgumentError('Unsupported document kind or ID.');
    }
    final encoded = jsonEncode(payload);
    if (encoded.length > 1000000) {
      throw ArgumentError('Document exceeds the sync size limit.');
    }
    return database.transaction(() async {
      await ensureLocalAccountActive(database, userId);
      final previous = await get(kind, id);
      final revision = (previous?.revision ?? 0) + 1;
      final now = DateTime.now().toUtc();
      await database
          .into(database.userDocuments)
          .insertOnConflictUpdate(
            UserDocumentsCompanion(
              userId: Value(userId),
              kind: Value(kind),
              id: Value(id),
              payloadJson: Value(encoded),
              revision: Value(revision),
              remoteRevision: Value(previous?.remoteRevision ?? 0),
              deleted: Value(deleted),
              updatedAt: Value(now),
            ),
          );
      await database
          .into(database.syncOutboxEntries)
          .insert(
            SyncOutboxEntriesCompanion.insert(
              operationId: const Uuid().v4(),
              userId: Value(userId),
              entityType: kind,
              entityId: id,
              entityRevision: revision,
              operationKind: deleted ? 'delete' : 'upsert',
              payloadJson: encoded,
              createdAt: now,
              updatedAt: now,
            ),
          );
      return (await get(kind, id))!;
    });
  }

  /// Acknowledges the captured operation only; edits made during the request
  /// retain a larger local revision and remain queued.
  Future<void> acknowledge(String operationId, int remoteRevision) =>
      database.transaction(() async {
        final operation =
            await (database.select(database.syncOutboxEntries)..where(
                  (t) =>
                      t.operationId.equals(operationId) &
                      t.userId.equals(userId),
                ))
                .getSingle();
        if (remoteRevision < 1) throw ArgumentError('Invalid remote revision.');
        final current =
            await (database.select(database.userDocuments)..where(
                  (t) =>
                      t.userId.equals(userId) &
                      t.kind.equals(operation.entityType) &
                      t.id.equals(operation.entityId),
                ))
                .getSingleOrNull();
        if (current == null) throw StateError('Sync document is missing.');
        if (operation.entityRevision > current.revision) {
          throw StateError('Invalid local revision.');
        }
        // Delayed acknowledgements must never roll back newer confirmed edits.
        final acknowledged = operation.entityRevision > current.syncedRevision
            ? operation.entityRevision
            : current.syncedRevision;
        final confirmedRemote = remoteRevision > current.remoteRevision
            ? remoteRevision
            : current.remoteRevision;
        await (database.update(database.userDocuments)..where(
              (t) =>
                  t.userId.equals(userId) &
                  t.kind.equals(operation.entityType) &
                  t.id.equals(operation.entityId),
            ))
            .write(
              UserDocumentsCompanion(
                syncedRevision: Value(acknowledged),
                remoteRevision: Value(confirmedRemote),
              ),
            );
        await (database.update(database.syncOutboxEntries)..where(
              (t) =>
                  t.operationId.equals(operationId) & t.userId.equals(userId),
            ))
            .write(
              SyncOutboxEntriesCompanion(
                status: const Value('synced'),
                lastError: const Value(null),
                updatedAt: Value(DateTime.now().toUtc()),
              ),
            );
      });

  Future<void> applyRemote({
    required String kind,
    required String id,
    required Map<String, dynamic> payload,
    required int revision,
    required bool deleted,
  }) => database.transaction(() async {
    await ensureLocalAccountActive(database, userId);
    if (!kinds.contains(kind) || revision < 1) {
      throw ArgumentError('Invalid sync record.');
    }
    final current = await get(kind, id);
    if (current != null && revision <= current.remoteRevision) return;
    if (current?.pending ?? false) throw DocumentConflict(kind, id);
    final localRevision = (current?.revision ?? 0) + 1;
    await database
        .into(database.userDocuments)
        .insertOnConflictUpdate(
          UserDocumentsCompanion.insert(
            userId: userId,
            kind: kind,
            id: id,
            payloadJson: jsonEncode(payload),
            revision: Value(localRevision),
            syncedRevision: Value(localRevision),
            remoteRevision: Value(revision),
            deleted: Value(deleted),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  });

  /// Deliberate conflict choice: use the fetched server revision as the next
  /// compare-and-swap base, retaining the local data in a new queued operation.
  Future<void> keepLocalAfterConflict(
    String kind,
    String id,
    int serverRevision,
  ) => database.transaction(() async {
    final current = await get(kind, id);
    if (current == null) throw StateError('Document is missing.');
    await (database.update(database.syncOutboxEntries)..where(
          (t) =>
              t.userId.equals(userId) &
              t.entityType.equals(kind) &
              t.entityId.equals(id) &
              t.status.isNotIn(['synced']),
        ))
        .write(const SyncOutboxEntriesCompanion(status: Value('synced')));
    await (database.update(database.userDocuments)..where(
          (t) =>
              t.userId.equals(userId) & t.kind.equals(kind) & t.id.equals(id),
        ))
        .write(UserDocumentsCompanion(remoteRevision: Value(serverRevision)));
    await _write(kind, id, current.payload, current.deleted);
  });

  Future<void> useRemoteAfterConflict({
    required String kind,
    required String id,
    required Map<String, dynamic> payload,
    required int revision,
    required bool deleted,
  }) => database.transaction(() async {
    await (database.update(database.syncOutboxEntries)..where(
          (t) =>
              t.userId.equals(userId) &
              t.entityType.equals(kind) &
              t.entityId.equals(id),
        ))
        .write(const SyncOutboxEntriesCompanion(status: Value('synced')));
    final current = await get(kind, id);
    if (current != null) {
      await (database.update(database.userDocuments)..where(
            (t) =>
                t.userId.equals(userId) & t.kind.equals(kind) & t.id.equals(id),
          ))
          .write(
            UserDocumentsCompanion(
              syncedRevision: Value(current.revision),
              remoteRevision: const Value(0),
            ),
          );
    }
    await applyRemote(
      kind: kind,
      id: id,
      payload: payload,
      revision: revision,
      deleted: deleted,
    );
  });
}
