import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/core/database/app_database.dart' hide UserDocument;
import 'package:liftflow/features/sync/data/document_sync_service.dart';
import 'package:liftflow/features/sync/data/sync_transport.dart';
import 'package:liftflow/features/workout/data/development_workout_fixture.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';

class _Cloud implements SyncTransport {
  final records = <String, RemoteSyncRecord>{};
  final operations = <String, (String, int)>{};
  int cursor = 0;
  bool loseResponse = false;
  @override
  Future<int> push({
    required String operationId,
    required String kind,
    required String id,
    required int baseRevision,
    required Map<String, dynamic> payload,
    required bool deleted,
  }) async {
    final request = jsonEncode([kind, id, baseRevision, payload, deleted]);
    final prior = operations[operationId];
    if (prior != null) {
      expect(
        request,
        prior.$1,
        reason: 'Retries must replay exactly the same request',
      );
      return prior.$2;
    }
    final key = '$kind:$id';
    final old = records[key];
    if ((old?.revision ?? 0) != baseRevision) throw const SyncConflict();
    final next = baseRevision + 1;
    records[key] = RemoteSyncRecord(
      kind: kind,
      id: id,
      payload: payload,
      deleted: deleted,
      revision: next,
      cursor: ++cursor,
    );
    operations[operationId] = (request, next);
    if (loseResponse) {
      loseResponse = false;
      throw StateError('Connection dropped after server commit');
    }
    return next;
  }

  @override
  Future<List<RemoteSyncRecord>> pull(int after) async =>
      records.values.where((r) => r.cursor > after).toList()
        ..sort((a, b) => a.cursor.compareTo(b.cursor));
  @override
  Future<RemoteSyncRecord> read(String kind, String id) async =>
      records['$kind:$id']!;
}

void main() {
  const owner = '11111111-1111-4111-8111-111111111111';
  late AppDatabase a;
  late AppDatabase b;
  late DriftWorkoutStore wa;
  late DriftWorkoutStore wb;
  late UserDocumentStore da;
  late UserDocumentStore db;
  late _Cloud cloud;
  DocumentSyncService sync(
    UserDocumentStore docs,
    DriftWorkoutStore workouts, {
    bool Function()? active,
  }) => DocumentSyncService(
    documents: docs,
    transport: cloud,
    project: workouts.projectRemote,
    isCurrent: active ?? () => true,
  );
  setUp(() {
    a = AppDatabase.forTesting(NativeDatabase.memory());
    b = AppDatabase.forTesting(NativeDatabase.memory());
    wa = DriftWorkoutStore(
      database: a,
      seedDevelopmentFixture: false,
      userId: owner,
    );
    wb = DriftWorkoutStore(
      database: b,
      seedDevelopmentFixture: false,
      userId: owner,
    );
    da = UserDocumentStore(database: a, userId: owner);
    db = UserDocumentStore(database: b, userId: owner);
    cloud = _Cloud();
  });
  tearDown(() async {
    await a.close();
    await b.close();
  });

  test('two devices restore plans, sets, notes and later edits without duplicate outbox writes', () async {
    var state = await wa.startSession(
      buildDevelopmentWorkoutFixture(DateTime.now()),
    );
    state = await wa.updateDraft(state: state, weightKg: 72.5, reps: 9);
    state = await wa.logCurrentSet(state: state, rir: 2);
    state = await wa.updateNotes(state, 'Private note remains account data');
    await wa.finishSession(state);
    await sync(da, wa).run();
    await sync(db, wb).run();
    expect(await wb.listPlans(), hasLength(1));
    final restored = (await wb.history()).single;
    expect(restored.sessionId, state.sessionId);
    expect(restored.completedSets.single.weightKg, 72.5);
    expect(restored.completedSets.single.rir, 2);
    expect(restored.notes, state.notes);
    expect(await wb.pendingOperations(), isEmpty);
    await wb.editLoggedSet(
      restored.sessionId,
      restored.completedSets.single.id,
      reps: 11,
    );
    await sync(db, wb).run();
    await sync(da, wa).run();
    expect((await wa.history()).single.completedSets.single.reps, 11);
    await sync(db, wb).run();
    expect(await wb.history(), hasLength(1));
    expect(await wb.pendingOperations(), isEmpty);
  });
  test(
    'lost response survives service restart and replays a durable CAS base',
    () async {
      const id = '22222222-2222-4222-8222-222222222222';
      await da.put('body', id, {'weight_kg': 80, 'date': '2026-10-31'});
      cloud.loseResponse = true;
      await expectLater(sync(da, wa).run(), throwsStateError);
      final operation = (await a.select(a.syncOutboxEntries).get()).single;
      expect(operation.baseRemoteRevision, 0);
      await (a.update(a.syncOutboxEntries)
            ..where((t) => t.operationId.equals(operation.operationId)))
          .write(const SyncOutboxEntriesCompanion(nextAttemptAt: Value(null)));
      await sync(da, wa).run();
      expect(cloud.operations, hasLength(1));
      expect((await da.get('body', id))!.remoteRevision, 1);
      expect((await da.get('body', id))!.pending, isFalse);
    },
  );
  test(
    'concurrent edits require an explicit choice and preserve local data',
    () async {
      var state = await wa.startSession(
        buildDevelopmentWorkoutFixture(DateTime.now()),
      );
      state = await wa.logCurrentSet(state: state);
      state = await wa.finishSession(state);
      await sync(da, wa).run();
      await sync(db, wb).run();
      final set = state.completedSets.single;
      await wa.editLoggedSet(state.sessionId, set.id, reps: 12);
      await wb.editLoggedSet(state.sessionId, set.id, reps: 6);
      await sync(da, wa).run();
      await expectLater(sync(db, wb).run(), throwsA(isA<DocumentConflict>()));
      expect((await wb.history()).single.completedSets.single.reps, 6);
      await sync(db, wb).resolve(
        'workout',
        state.sessionId,
        keepLocal: true,
        expectedRemoteRevision:
            cloud.records['workout:${state.sessionId}']!.revision,
      );
      await sync(db, wb).run();
      await sync(da, wa).run();
      expect((await wa.history()).single.completedSets.single.reps, 6);
    },
  );
  test(
    'workout tombstone removes restored history and does not resurrect',
    () async {
      var state = await wa.startSession(
        buildDevelopmentWorkoutFixture(DateTime.now()),
      );
      state = await wa.finishSession(await wa.logCurrentSet(state: state));
      await sync(da, wa).run();
      await sync(db, wb).run();
      await wa.deleteSession(state.sessionId);
      await sync(da, wa).run();
      await sync(db, wb).run();
      expect(await wb.history(), isEmpty);
      await sync(db, wb).run();
      expect(await wb.history(), isEmpty);
    },
  );
  test(
    'invalid remote projection rolls back document and cursor together',
    () async {
      const id = '22222222-2222-4222-8222-222222222222';
      cloud.records['workout:$id'] = const RemoteSyncRecord(
        kind: 'workout',
        id: id,
        payload: {'id': id, 'status': 'completed', 'name': 'Invalid'},
        deleted: false,
        revision: 1,
        cursor: 1,
      );
      await expectLater(sync(db, wb).run(), throwsA(isA<FormatException>()));
      expect(await db.get('workout', id), isNull);
      expect(await b.select(b.localSyncStates).get(), isEmpty);
      expect(await wb.history(), isEmpty);
    },
  );
  test(
    'account change during network request cannot acknowledge or import data',
    () async {
      const id = '22222222-2222-4222-8222-222222222222';
      await da.put('body', id, {'weight_kg': 80});
      var current = true;
      final service = DocumentSyncService(
        documents: da,
        transport: _Switching(cloud, () => current = false),
        project: wa.projectRemote,
        isCurrent: () => current,
      );
      await expectLater(service.run(), throwsA(isA<StaleSyncSession>()));
      expect((await da.get('body', id))!.pending, isTrue);
      expect(
        await UserDocumentStore(
          database: a,
          userId: 'another-account',
        ).all('body'),
        isEmpty,
      );
    },
  );
  test('active local workout survives automatic cloud updates until explicit choice', () async {
    var state = await wa.startSession(
      buildDevelopmentWorkoutFixture(DateTime.now()),
    );
    await sync(da, wa).run();
    await sync(db, wb).run();
    state = await wa.logCurrentSet(state: state);
    await sync(da, wa).run();
    await expectLater(sync(db, wb).run(), throwsA(isA<DocumentConflict>()));
    expect((await wb.recoverActiveSession())!.completedSets, isEmpty);
    final latest = await cloud.read('workout', state.sessionId);
    await sync(db, wb).resolve(
      'workout',
      state.sessionId,
      keepLocal: false,
      expectedRemoteRevision: latest.revision,
    );
    expect((await wb.recoverActiveSession())!.completedSets, hasLength(1));
  });
  test(
    'resolution rejects a cloud revision that changed after review',
    () async {
      const id = '22222222-2222-4222-8222-222222222222';
      await da.put('body', id, {'weight_kg': 80, 'date': '2026-10-31'});
      await sync(da, wa).run();
      await sync(db, wb).run();
      await da.put('body', id, {'weight_kg': 82, 'date': '2026-10-31'});
      await sync(da, wa).run();
      await expectLater(
        sync(
          db,
          wb,
        ).resolve('body', id, keepLocal: false, expectedRemoteRevision: 1),
        throwsA(isA<SyncConflict>()),
      );
      expect((await db.get('body', id))!.payload['weight_kg'], 80);
    },
  );
  test(
    'plan tombstone hides the routine and retains immutable workout history',
    () async {
      final state = await wa.startSession(
        buildDevelopmentWorkoutFixture(DateTime.now()),
      );
      await wa.finishSession(state);
      await sync(da, wa).run();
      await sync(db, wb).run();
      await da.delete('plan', state.plan.id);
      await sync(da, wa).run();
      await sync(db, wb).run();
      expect(await wb.listPlans(), isEmpty);
      expect((await wb.history()).single.plan.name, state.plan.name);
    },
  );
}

class _Switching implements SyncTransport {
  _Switching(this.cloud, this.switchAccount);
  final _Cloud cloud;
  final void Function() switchAccount;
  @override
  Future<int> push({
    required String operationId,
    required String kind,
    required String id,
    required int baseRevision,
    required Map<String, dynamic> payload,
    required bool deleted,
  }) async {
    final result = await cloud.push(
      operationId: operationId,
      kind: kind,
      id: id,
      baseRevision: baseRevision,
      payload: payload,
      deleted: deleted,
    );
    switchAccount();
    return result;
  }

  @override
  Future<List<RemoteSyncRecord>> pull(int after) => cloud.pull(after);
  @override
  Future<RemoteSyncRecord> read(String kind, String id) => cloud.read(kind, id);
}
