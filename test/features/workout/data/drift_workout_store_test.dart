import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/core/ids/id_generator.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';

void main() {
  late DateTime now;
  late AppDatabase database;
  late DriftWorkoutStore store;

  setUp(() {
    now = DateTime(2026, 10, 23, 8);
    database = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftWorkoutStore(
      database: database,
      seedDevelopmentFixture: true,
      clock: () => now,
    );
  });

  tearDown(() => database.close());

  test('creates and reads immutable plan and exercise snapshots', () async {
    final plan = await store.getTodayWorkout();
    final session = await store.startSession(plan);

    expect(plan.version, 1);
    expect(plan.exercises, hasLength(4));
    expect(session.plan.id, plan.id);
    expect(session.plan.exercises.first.name, 'Barbell Bench Press');

    final planRows = await database.select(database.workoutPlanVersions).get();
    final snapshotRows = await database.select(database.sessionExercises).get();
    expect(planRows, hasLength(1));
    expect(snapshotRows, hasLength(4));
  });

  test(
    'persists draft values, actual set values, rest deadline, and outbox',
    () async {
      final plan = await store.getTodayWorkout();
      var session = await store.startSession(plan);
      session = await store.updateDraft(
        state: session,
        weightKg: 62.5,
        reps: 7,
      );
      session = await store.logCurrentSet(state: session, rpe: 8);

      final recovered = await store.recoverActiveSession();
      final set = recovered!.completedSets.single;
      expect(set.targetWeightKg, 60);
      expect(set.targetReps, 8);
      expect(set.weightKg, 62.5);
      expect(set.reps, 7);
      expect(set.rpe, 8);
      expect(recovered.activeSetIndex, 1);
      expect(recovered.restEndsAt, now.add(const Duration(seconds: 90)));

      final pending = await store.pendingOperations();
      expect(pending, isNotEmpty);
      expect(
        pending.map((operation) => operation.entityType),
        containsAll(['workout_session', 'logged_set']),
      );
    },
  );

  test('stale concurrent set commands are idempotent', () async {
    final plan = await store.getTodayWorkout();
    final session = await store.startSession(plan);

    await Future.wait([
      store.logCurrentSet(state: session),
      store.logCurrentSet(state: session),
    ]);

    final rows = await database.select(database.workoutSetLogs).get();
    final recovered = await store.recoverActiveSession();
    expect(rows.where((row) => row.deletedAt == null), hasLength(1));
    expect(recovered!.completedSets, hasLength(1));
    expect(recovered.activeSetIndex, 1);
  });

  test(
    'rolls back set and session changes when outbox insertion fails',
    () async {
      await database.close();
      database = AppDatabase.forTesting(NativeDatabase.memory());
      const conflictingOperationId = '00000000-0000-7000-8000-000000007008';
      final ids = _SequenceIdGenerator([
        '00000000-0000-7000-8000-000000007001',
        '00000000-0000-7000-8000-000000007002',
        '00000000-0000-7000-8000-000000007003',
        '00000000-0000-7000-8000-000000007004',
        '00000000-0000-7000-8000-000000007005',
        '00000000-0000-7000-8000-000000007006',
        '00000000-0000-7000-8000-000000007007',
        conflictingOperationId,
      ]);
      store = DriftWorkoutStore(
        database: database,
        seedDevelopmentFixture: true,
        idGenerator: ids,
        clock: () => now,
      );
      final plan = await store.getTodayWorkout();
      final session = await store.startSession(plan);
      await database
          .into(database.syncOutboxEntries)
          .insert(
            SyncOutboxEntriesCompanion.insert(
              operationId: conflictingOperationId,
              entityType: 'test',
              entityId: 'test',
              entityRevision: 1,
              operationKind: 'upsert',
              payloadJson: '{}',
              createdAt: now,
              updatedAt: now,
            ),
          );

      await expectLater(store.logCurrentSet(state: session), throwsA(anything));

      final setRows = await database.select(database.workoutSetLogs).get();
      final recovered = await store.recoverActiveSession();
      expect(setRows, isEmpty);
      expect(recovered!.activeSetIndex, 0);
      expect(recovered.completedSets, isEmpty);
    },
  );

  test('outbox retry metadata changes without losing the operation', () async {
    final plan = await store.getTodayWorkout();
    await store.startSession(plan);
    final operation = (await store.pendingOperations()).first;
    final retryAt = now.add(const Duration(minutes: 5));

    await store.markAttemptFailed(
      operationId: operation.operationId,
      error: 'offline',
      nextAttemptAt: retryAt,
    );

    final row =
        await (database.select(database.syncOutboxEntries)..where(
              (table) => table.operationId.equals(operation.operationId),
            ))
            .getSingle();
    expect(row.status, 'failed');
    expect(row.retryCount, 1);
    expect(row.nextAttemptAt, retryAt);
    expect(row.lastError, 'offline');
  });

  test(
    'recovers an unfinished workout after closing and reopening SQLite',
    () async {
      await database.close();
      final tempDirectory = await Directory.systemTemp.createTemp(
        'liftflow-recovery-',
      );
      final file = File(
        '${tempDirectory.path}${Platform.pathSeparator}workout.sqlite',
      );
      database = AppDatabase.forTesting(NativeDatabase(file));
      store = DriftWorkoutStore(
        database: database,
        seedDevelopmentFixture: true,
        clock: () => now,
      );
      final plan = await store.getTodayWorkout();
      var session = await store.startSession(plan);
      session = await store.updateDraft(state: session, weightKg: 65, reps: 6);
      await store.logCurrentSet(state: session);
      await database.close();

      database = AppDatabase.forTesting(NativeDatabase(file));
      store = DriftWorkoutStore(
        database: database,
        seedDevelopmentFixture: false,
        clock: () => now,
      );
      final recovered = await store.recoverActiveSession();

      expect(recovered, isNotNull);
      expect(recovered!.completedSets, hasLength(1));
      expect(recovered.completedSets.single.weightKg, 65);
      expect(recovered.completedSets.single.reps, 6);
      expect(recovered.activeSetIndex, 1);
      expect(recovered.restEndsAt, now.add(const Duration(seconds: 90)));

      await database.close();
      await tempDirectory.delete(recursive: true);
    },
  );
}

class _SequenceIdGenerator implements IdGenerator {
  _SequenceIdGenerator(this._ids);

  final List<String> _ids;
  var _index = 0;

  @override
  String next() => _ids[_index++];
}
