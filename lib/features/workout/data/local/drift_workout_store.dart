import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:liftflow/core/database/app_database.dart' hide WorkoutPlan;
import 'package:liftflow/core/ids/id_generator.dart';
import 'package:liftflow/features/workout/data/development_workout_fixture.dart';
import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';
import 'package:liftflow/features/workout/domain/repositories/sync_outbox_repository.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_repository.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_session_repository.dart';

typedef DatabaseClock = DateTime Function();

class DriftWorkoutStore
    implements
        WorkoutRepository,
        WorkoutSessionRepository,
        SyncOutboxRepository {
  factory DriftWorkoutStore({
    required AppDatabase database,
    required bool seedDevelopmentFixture,
    IdGenerator idGenerator = const UuidV7Generator(),
    DatabaseClock? clock,
  }) {
    return DriftWorkoutStore._(
      database,
      seedDevelopmentFixture,
      idGenerator,
      clock ?? DateTime.now,
    );
  }

  DriftWorkoutStore._(
    this._database,
    this._seedDevelopmentFixture,
    this._idGenerator,
    this._clock,
  );

  final AppDatabase _database;
  final bool _seedDevelopmentFixture;
  final IdGenerator _idGenerator;
  final DatabaseClock _clock;

  @override
  Future<WorkoutPlan> getTodayWorkout() async {
    if (_seedDevelopmentFixture) {
      await _ensureDevelopmentFixture();
    }

    final version =
        await (_database.select(_database.workoutPlanVersions)
              ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    if (version == null) {
      throw StateError('No local workout plan is available.');
    }
    return _loadPlanVersion(version);
  }

  Future<void> _ensureDevelopmentFixture() async {
    final existing =
        await (_database.select(_database.workoutPlanVersions)
              ..where((table) => table.id.equals(developmentPlanVersionId)))
            .getSingleOrNull();
    if (existing != null) {
      return;
    }

    final now = _clock();
    final plan = buildDevelopmentWorkoutFixture(now);
    await _database.transaction(() async {
      await _database
          .into(_database.workoutPlans)
          .insert(
            WorkoutPlansCompanion.insert(
              id: plan.planId,
              createdAt: now,
              updatedAt: now,
            ),
            mode: InsertMode.insertOrIgnore,
          );

      for (final exercise in plan.exercises) {
        await _database
            .into(_database.exerciseCatalogEntries)
            .insert(
              ExerciseCatalogEntriesCompanion.insert(
                id: exercise.id,
                canonicalName: exercise.name,
                primaryMuscleGroup: 'upper-body',
                equipment: 'gym',
                usesExternalLoad: Value(exercise.isExternalLoad),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
        await _database
            .into(_database.exerciseDefinitions)
            .insert(
              ExerciseDefinitionsCompanion.insert(
                id: _definitionIdFor(exercise.id),
                catalogEntryId: exercise.id,
                definitionVersion: 1,
                displayName: exercise.name,
                createdAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }

      await _database
          .into(_database.workoutPlanVersions)
          .insert(
            WorkoutPlanVersionsCompanion.insert(
              id: plan.id,
              planId: plan.planId,
              versionNumber: plan.version,
              name: plan.name,
              focus: plan.focus,
              scheduledDate: plan.scheduledDate,
              estimatedDurationSeconds: plan.estimatedDuration.inSeconds,
              createdAt: now,
            ),
          );

      for (var index = 0; index < plan.exercises.length; index++) {
        final exercise = plan.exercises[index];
        await _database
            .into(_database.workoutPlanExercises)
            .insert(
              WorkoutPlanExercisesCompanion.insert(
                id: exercise.prescriptionId!,
                planVersionId: plan.id,
                exerciseDefinitionId: _definitionIdFor(exercise.id),
                exerciseCatalogId: exercise.id,
                position: index,
                nameSnapshot: exercise.name,
                targetWorkingSets: exercise.targetSets,
                targetReps: exercise.targetReps,
                targetWeightKg: exercise.targetWeightKg,
                restSeconds: exercise.restDuration.inSeconds,
                progressionIncrementKg: exercise.progressionIncrementKg,
                createdAt: now,
              ),
            );
      }
    });
  }

  String _definitionIdFor(String catalogId) {
    final suffix = catalogId.substring(catalogId.length - 3);
    final prefix = catalogId.substring(0, catalogId.length - 3);
    return '${prefix}3${suffix.substring(1)}';
  }

  Future<WorkoutPlan> _loadPlanVersion(WorkoutPlanVersion version) async {
    final prescriptions =
        await (_database.select(_database.workoutPlanExercises)
              ..where((table) => table.planVersionId.equals(version.id))
              ..orderBy([(table) => OrderingTerm.asc(table.position)]))
            .get();

    return WorkoutPlan(
      id: version.id,
      planId: version.planId,
      version: version.versionNumber,
      name: version.name,
      focus: version.focus,
      scheduledDate: version.scheduledDate,
      estimatedDuration: Duration(seconds: version.estimatedDurationSeconds),
      exercises: [for (final row in prescriptions) _planExerciseFromRow(row)],
    );
  }

  ExercisePrescription _planExerciseFromRow(WorkoutPlanExercise row) {
    return ExercisePrescription(
      id: row.exerciseCatalogId,
      prescriptionId: row.id,
      name: row.nameSnapshot,
      targetSets: row.targetWorkingSets,
      targetReps: row.targetReps,
      targetWeightKg: row.targetWeightKg,
      restDuration: Duration(seconds: row.restSeconds),
      progressionIncrementKg: row.progressionIncrementKg,
    );
  }

  @override
  Future<WorkoutSessionState?> recoverActiveSession() async {
    final session =
        await (_database.select(_database.workoutSessions)
              ..where((table) => table.status.equals('active'))
              ..orderBy([(table) => OrderingTerm.desc(table.clientUpdatedAt)])
              ..limit(1))
            .getSingleOrNull();
    return session == null ? null : _loadSession(session.id);
  }

  @override
  Future<WorkoutSessionState> startSession(WorkoutPlan plan) async {
    final recovered = await recoverActiveSession();
    if (recovered != null) {
      return recovered;
    }

    final now = _clock();
    final sessionId = _idGenerator.next();
    await _database.transaction(() async {
      await _database
          .into(_database.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              id: sessionId,
              planVersionId: Value(plan.id),
              status: 'active',
              startedAt: now,
              timezoneOffsetMinutes: now.timeZoneOffset.inMinutes,
              currentWeightKg: plan.exercises.first.targetWeightKg,
              currentReps: plan.exercises.first.targetReps,
              clientUpdatedAt: now,
            ),
          );

      for (var index = 0; index < plan.exercises.length; index++) {
        final exercise = plan.exercises[index];
        await _database
            .into(_database.sessionExercises)
            .insert(
              SessionExercisesCompanion.insert(
                id: _idGenerator.next(),
                sessionId: sessionId,
                planExerciseId: Value(exercise.prescriptionId),
                exerciseCatalogId: exercise.id,
                position: index,
                nameSnapshot: exercise.name,
                targetWorkingSets: exercise.targetSets,
                targetReps: exercise.targetReps,
                targetWeightKg: exercise.targetWeightKg,
                restSeconds: exercise.restDuration.inSeconds,
                progressionIncrementKg: exercise.progressionIncrementKg,
                createdAt: now,
              ),
            );
      }

      await _queueOperation(
        entityType: 'workout_session',
        entityId: sessionId,
        entityRevision: 1,
        operationKind: 'upsert',
        payload: {
          'id': sessionId,
          'plan_version_id': plan.id,
          'status': 'active',
          'started_at': now.toUtc().toIso8601String(),
          'revision': 1,
        },
        now: now,
      );
    });
    return _loadSession(sessionId);
  }

  @override
  Future<WorkoutSessionState> updateDraft({
    required WorkoutSessionState state,
    required double weightKg,
    required int reps,
  }) async {
    final now = _clock();
    await _database.transaction(() async {
      final session = await _requiredSession(state.sessionId);
      _requireActive(session);
      final revision = session.revision + 1;
      await (_database.update(
        _database.workoutSessions,
      )..where((table) => table.id.equals(session.id))).write(
        WorkoutSessionsCompanion(
          currentWeightKg: Value(weightKg),
          currentReps: Value(reps),
          clientUpdatedAt: Value(now),
          revision: Value(revision),
        ),
      );
      await _queueSessionUpsert(session.id, revision, now);
    });
    return _loadSession(state.sessionId);
  }

  @override
  Future<WorkoutSessionState> logCurrentSet({
    required WorkoutSessionState state,
    WorkoutSetType setType = WorkoutSetType.working,
    double? rpe,
  }) async {
    final now = _clock();
    await _database.transaction(() async {
      final session = await _requiredSession(state.sessionId);
      _requireActive(session);
      if (session.activeExerciseIndex != state.activeExerciseIndex ||
          session.activeSetIndex != state.activeSetIndex) {
        // The same user action was already committed by another in-flight call.
        return;
      }
      final sessionExercise = await _sessionExerciseAt(
        session.id,
        session.activeExerciseIndex,
      );
      final setNumber = session.activeSetIndex + 1;
      final setTypeValue = setType.name;

      final existing =
          await (_database.select(_database.workoutSetLogs)..where(
                (table) =>
                    table.sessionExerciseId.equals(sessionExercise.id) &
                    table.setType.equals(setTypeValue) &
                    table.setNumber.equals(setNumber),
              ))
              .getSingleOrNull();
      if (existing != null && existing.deletedAt == null) {
        return;
      }

      final setId = existing?.id ?? _idGenerator.next();
      final setRevision = (existing?.revision ?? 0) + 1;
      final setCompanion = WorkoutSetLogsCompanion(
        id: Value(setId),
        sessionId: Value(session.id),
        sessionExerciseId: Value(sessionExercise.id),
        exerciseCatalogId: Value(sessionExercise.exerciseCatalogId),
        setNumber: Value(setNumber),
        setType: Value(setTypeValue),
        targetWeightKg: Value(sessionExercise.targetWeightKg),
        targetReps: Value(sessionExercise.targetReps),
        actualWeightKg: Value(session.currentWeightKg),
        actualReps: Value(session.currentReps),
        rpe: Value(rpe),
        completedAt: Value(now),
        clientUpdatedAt: Value(now),
        deletedAt: const Value(null),
        revision: Value(setRevision),
      );
      if (existing == null) {
        await _database.into(_database.workoutSetLogs).insert(setCompanion);
      } else {
        await (_database.update(
          _database.workoutSetLogs,
        )..where((table) => table.id.equals(setId))).write(setCompanion);
      }

      final exercises =
          await (_database.select(_database.sessionExercises)
                ..where((table) => table.sessionId.equals(session.id))
                ..orderBy([(table) => OrderingTerm.asc(table.position)]))
              .get();
      final totalSets = exercises.fold<int>(
        0,
        (total, exercise) => total + exercise.targetWorkingSets,
      );
      final completedCount = await _completedSetCount(session.id);
      final isComplete = completedCount >= totalSets;

      var nextExerciseIndex = session.activeExerciseIndex;
      var nextSetIndex = session.activeSetIndex + 1;
      var nextWeight = session.currentWeightKg;
      var nextReps = session.currentReps;
      if (!isComplete) {
        if (nextSetIndex >= sessionExercise.targetWorkingSets) {
          nextExerciseIndex += 1;
          nextSetIndex = 0;
        }
        final nextExercise = exercises[nextExerciseIndex];
        nextWeight = nextExercise.targetWeightKg;
        nextReps = nextExercise.targetReps;
      }

      final sessionRevision = session.revision + 1;
      await (_database.update(
        _database.workoutSessions,
      )..where((table) => table.id.equals(session.id))).write(
        WorkoutSessionsCompanion(
          status: Value(isComplete ? 'completed' : 'active'),
          completedAt: Value(isComplete ? now : null),
          activeExerciseIndex: Value(nextExerciseIndex),
          activeSetIndex: Value(nextSetIndex),
          currentWeightKg: Value(nextWeight),
          currentReps: Value(nextReps),
          restEndsAt: Value(
            isComplete
                ? null
                : now.add(Duration(seconds: sessionExercise.restSeconds)),
          ),
          clientUpdatedAt: Value(now),
          revision: Value(sessionRevision),
        ),
      );

      await _queueOperation(
        entityType: 'logged_set',
        entityId: setId,
        entityRevision: setRevision,
        operationKind: 'upsert',
        payload: {
          'id': setId,
          'session_id': session.id,
          'session_exercise_id': sessionExercise.id,
          'exercise_catalog_id': sessionExercise.exerciseCatalogId,
          'set_number': setNumber,
          'set_type': setTypeValue,
          'target_weight_kg': sessionExercise.targetWeightKg,
          'target_reps': sessionExercise.targetReps,
          'actual_weight_kg': session.currentWeightKg,
          'actual_reps': session.currentReps,
          'rpe': rpe,
          'completed_at': now.toUtc().toIso8601String(),
          'revision': setRevision,
        },
        now: now,
      );
      await _queueSessionUpsert(session.id, sessionRevision, now);
    });
    return _loadSession(state.sessionId);
  }

  @override
  Future<WorkoutSessionState> clearRest(WorkoutSessionState state) async {
    final now = _clock();
    await _database.transaction(() async {
      final session = await _requiredSession(state.sessionId);
      if (session.restEndsAt == null) {
        return;
      }
      final revision = session.revision + 1;
      await (_database.update(
        _database.workoutSessions,
      )..where((table) => table.id.equals(session.id))).write(
        WorkoutSessionsCompanion(
          restEndsAt: const Value(null),
          clientUpdatedAt: Value(now),
          revision: Value(revision),
        ),
      );
      await _queueSessionUpsert(session.id, revision, now);
    });
    return _loadSession(state.sessionId);
  }

  @override
  Future<WorkoutSessionState> undoLastSet(WorkoutSessionState state) async {
    final now = _clock();
    await _database.transaction(() async {
      final session = await _requiredSession(state.sessionId);
      final latest =
          await (_database.select(_database.workoutSetLogs)
                ..where(
                  (table) =>
                      table.sessionId.equals(session.id) &
                      table.deletedAt.isNull(),
                )
                ..orderBy([(table) => OrderingTerm.desc(table.completedAt)])
                ..limit(1))
              .getSingleOrNull();
      if (latest == null) {
        return;
      }
      final exercise =
          await (_database.select(_database.sessionExercises)
                ..where((table) => table.id.equals(latest.sessionExerciseId)))
              .getSingle();
      final setRevision = latest.revision + 1;
      await (_database.update(
        _database.workoutSetLogs,
      )..where((table) => table.id.equals(latest.id))).write(
        WorkoutSetLogsCompanion(
          deletedAt: Value(now),
          clientUpdatedAt: Value(now),
          revision: Value(setRevision),
        ),
      );

      final sessionRevision = session.revision + 1;
      await (_database.update(
        _database.workoutSessions,
      )..where((table) => table.id.equals(session.id))).write(
        WorkoutSessionsCompanion(
          status: const Value('active'),
          completedAt: const Value(null),
          activeExerciseIndex: Value(exercise.position),
          activeSetIndex: Value(latest.setNumber - 1),
          currentWeightKg: Value(latest.actualWeightKg),
          currentReps: Value(latest.actualReps),
          restEndsAt: const Value(null),
          clientUpdatedAt: Value(now),
          revision: Value(sessionRevision),
        ),
      );
      await _queueOperation(
        entityType: 'logged_set',
        entityId: latest.id,
        entityRevision: setRevision,
        operationKind: 'delete',
        payload: {
          'id': latest.id,
          'deleted_at': now.toUtc().toIso8601String(),
          'revision': setRevision,
        },
        now: now,
      );
      await _queueSessionUpsert(session.id, sessionRevision, now);
    });
    return _loadSession(state.sessionId);
  }

  Future<WorkoutSessionState> _loadSession(String sessionId) async {
    final session = await _requiredSession(sessionId);
    final version = session.planVersionId == null
        ? null
        : await (_database.select(_database.workoutPlanVersions)
                ..where((table) => table.id.equals(session.planVersionId!)))
              .getSingleOrNull();
    final exercises =
        await (_database.select(_database.sessionExercises)
              ..where((table) => table.sessionId.equals(session.id))
              ..orderBy([(table) => OrderingTerm.asc(table.position)]))
            .get();
    if (exercises.isEmpty) {
      throw StateError('Session ${session.id} has no exercise snapshots.');
    }
    final setRows =
        await (_database.select(_database.workoutSetLogs)
              ..where(
                (table) =>
                    table.sessionId.equals(session.id) &
                    table.deletedAt.isNull(),
              )
              ..orderBy([(table) => OrderingTerm.asc(table.completedAt)]))
            .get();

    final domainExercises = [
      for (final row in exercises)
        ExercisePrescription(
          id: row.exerciseCatalogId,
          prescriptionId: row.id,
          name: row.nameSnapshot,
          targetSets: row.targetWorkingSets,
          targetReps: row.targetReps,
          targetWeightKg: row.targetWeightKg,
          restDuration: Duration(seconds: row.restSeconds),
          progressionIncrementKg: row.progressionIncrementKg,
        ),
    ];
    final plan = WorkoutPlan(
      id: version?.id ?? 'session-${session.id}',
      planId: version?.planId ?? 'session-${session.id}',
      version: version?.versionNumber ?? 1,
      name: version?.name ?? 'Workout',
      focus: version?.focus ?? '',
      scheduledDate: version?.scheduledDate ?? session.startedAt,
      estimatedDuration: Duration(
        seconds: version?.estimatedDurationSeconds ?? 0,
      ),
      exercises: domainExercises,
    );

    return WorkoutSessionState(
      sessionId: session.id,
      plan: plan,
      startedAt: session.startedAt,
      activeExerciseIndex: session.activeExerciseIndex,
      activeSetIndex: session.activeSetIndex,
      currentWeightKg: session.currentWeightKg,
      currentReps: session.currentReps,
      completedSets: [
        for (final row in setRows)
          LoggedSet(
            id: row.id,
            sessionExerciseId: row.sessionExerciseId,
            exerciseId: row.exerciseCatalogId,
            setNumber: row.setNumber,
            setType: WorkoutSetType.values.byName(row.setType),
            targetReps: row.targetReps,
            targetWeightKg: row.targetWeightKg,
            reps: row.actualReps,
            weightKg: row.actualWeightKg,
            rpe: row.rpe,
            completedAt: row.completedAt,
          ),
      ],
      status: WorkoutSessionStatus.values.byName(session.status),
      restEndsAt: session.restEndsAt,
      completedDuration: session.completedAt?.difference(session.startedAt),
    );
  }

  Future<WorkoutSession> _requiredSession(String id) async {
    final session = await (_database.select(
      _database.workoutSessions,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    if (session == null) {
      throw StateError('Workout session $id does not exist.');
    }
    return session;
  }

  void _requireActive(WorkoutSession session) {
    if (session.status != 'active') {
      throw StateError('Workout session ${session.id} is not active.');
    }
  }

  Future<SessionExercise> _sessionExerciseAt(String sessionId, int position) {
    return (_database.select(_database.sessionExercises)..where(
          (table) =>
              table.sessionId.equals(sessionId) &
              table.position.equals(position),
        ))
        .getSingle();
  }

  Future<int> _completedSetCount(String sessionId) async {
    final count = _database.workoutSetLogs.id.count();
    final query = _database.selectOnly(_database.workoutSetLogs)
      ..addColumns([count])
      ..where(
        _database.workoutSetLogs.sessionId.equals(sessionId) &
            _database.workoutSetLogs.deletedAt.isNull(),
      );
    return (await query.getSingle()).read(count) ?? 0;
  }

  Future<void> _queueSessionUpsert(
    String sessionId,
    int revision,
    DateTime now,
  ) {
    return _queueOperation(
      entityType: 'workout_session',
      entityId: sessionId,
      entityRevision: revision,
      operationKind: 'upsert',
      payload: {
        'id': sessionId,
        'revision': revision,
        'client_updated_at': now.toUtc().toIso8601String(),
      },
      now: now,
    );
  }

  Future<void> _queueOperation({
    required String entityType,
    required String entityId,
    required int entityRevision,
    required String operationKind,
    required Map<String, Object?> payload,
    required DateTime now,
  }) {
    return _database
        .into(_database.syncOutboxEntries)
        .insert(
          SyncOutboxEntriesCompanion.insert(
            operationId: _idGenerator.next(),
            entityType: entityType,
            entityId: entityId,
            entityRevision: entityRevision,
            operationKind: operationKind,
            payloadJson: jsonEncode(payload),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  @override
  Future<List<SyncOutboxOperation>> pendingOperations({int limit = 100}) async {
    final now = _clock();
    final rows =
        await (_database.select(_database.syncOutboxEntries)
              ..where(
                (table) =>
                    table.status.isIn(['pending', 'failed']) &
                    (table.nextAttemptAt.isNull() |
                        table.nextAttemptAt.isSmallerOrEqualValue(now)),
              )
              ..orderBy([(table) => OrderingTerm.asc(table.createdAt)])
              ..limit(limit))
            .get();
    return [for (final row in rows) _outboxOperationFromRow(row)];
  }

  @override
  Future<void> markAttemptFailed({
    required String operationId,
    required String error,
    required DateTime nextAttemptAt,
  }) async {
    final now = _clock();
    final row = await (_database.select(
      _database.syncOutboxEntries,
    )..where((table) => table.operationId.equals(operationId))).getSingle();
    await (_database.update(
      _database.syncOutboxEntries,
    )..where((table) => table.operationId.equals(operationId))).write(
      SyncOutboxEntriesCompanion(
        status: const Value('failed'),
        retryCount: Value(row.retryCount + 1),
        nextAttemptAt: Value(nextAttemptAt),
        lastAttemptAt: Value(now),
        lastError: Value(error),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> markSynced(String operationId) async {
    final now = _clock();
    await (_database.update(
      _database.syncOutboxEntries,
    )..where((table) => table.operationId.equals(operationId))).write(
      SyncOutboxEntriesCompanion(
        status: const Value('synced'),
        lastAttemptAt: Value(now),
        lastError: const Value(null),
        updatedAt: Value(now),
      ),
    );
  }

  SyncOutboxOperation _outboxOperationFromRow(SyncOutboxEntry row) {
    return SyncOutboxOperation(
      operationId: row.operationId,
      entityType: row.entityType,
      entityId: row.entityId,
      entityRevision: row.entityRevision,
      operationKind: row.operationKind,
      payloadJson: row.payloadJson,
      status: SyncOperationStatus.values.byName(row.status),
      retryCount: row.retryCount,
      nextAttemptAt: row.nextAttemptAt,
      lastAttemptAt: row.lastAttemptAt,
      lastError: row.lastError,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
