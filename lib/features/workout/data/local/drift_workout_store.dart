import 'package:liftflow/features/settings/domain/app_preferences.dart';
import 'package:liftflow/features/body/domain/body_measurement.dart';
import 'package:liftflow/features/exercises/domain/exercise_definition.dart'
    as catalog;
import 'package:liftflow/core/data/local_account_status.dart';
import 'package:liftflow/features/sync/data/sync_transport.dart';
import 'package:liftflow/features/sync/data/sync_snapshot.dart';

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:liftflow/core/data/user_document_store.dart';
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
    String? userId,
  }) {
    return DriftWorkoutStore._(
      database,
      seedDevelopmentFixture,
      idGenerator,
      clock ?? DateTime.now,
      userId,
    );
  }

  DriftWorkoutStore._(
    this._database,
    this._seedDevelopmentFixture,
    this._idGenerator,
    this._clock,
    this.userId,
  );

  final AppDatabase _database;
  final bool _seedDevelopmentFixture;
  final IdGenerator _idGenerator;
  final DatabaseClock _clock;
  final String? userId;
  AppDatabase get database => _database;
  Expression<bool> _owner(GeneratedColumn<String> column) =>
      userId == null ? column.isNull() : column.equals(userId!);
  UserDocumentStore? get documents => userId == null
      ? null
      : UserDocumentStore(database: _database, userId: userId!);

  @override
  Future<WorkoutPlan> getTodayWorkout() async {
    if (_seedDevelopmentFixture && userId == null) {
      await _ensureDevelopmentFixture();
    }

    final plans = await listPlans();
    if (plans.isEmpty) throw StateError('No local workout plan is available.');
    final now = _clock();
    final today = plans
        .where(
          (p) =>
              p.scheduledDate.year == now.year &&
              p.scheduledDate.month == now.month &&
              p.scheduledDate.day == now.day,
        )
        .toList();
    if (today.isNotEmpty) return today.first;
    final upcoming = plans.where((p) => p.scheduledDate.isAfter(now)).toList()
      ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
    return upcoming.isEmpty ? plans.first : upcoming.first;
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

  String _definitionIdFor(String catalogId) =>
      const Uuid().v5(Namespace.url.value, 'liftflow:definition:$catalogId');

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
              ..where(
                (table) =>
                    table.status.equals('active') &
                    table.deletedAt.isNull() &
                    _owner(table.userId),
              )
              ..orderBy([(table) => OrderingTerm.desc(table.clientUpdatedAt)])
              ..limit(1))
            .getSingleOrNull();
    return session == null ? null : _loadSession(session.id);
  }

  @override
  Future<WorkoutSessionState> startSession(WorkoutPlan plan) async {
    if (plan.exercises.isEmpty) {
      throw ArgumentError('Add an exercise before starting.');
    }
    final recovered = await recoverActiveSession();
    if (recovered != null) {
      return recovered;
    }

    final now = _clock();
    final sessionId = _idGenerator.next();
    await _database.transaction(() async {
      final insertedPlan = await _savePlanRows(plan);
      if (insertedPlan && documents != null) {
        await _queuePlanSnapshot(plan.id);
      }
      await _database
          .into(_database.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              id: sessionId,
              userId: Value(userId),
              name: Value(plan.name),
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
                planExerciseId: const Value(null),
                isExternalLoad: Value(exercise.isExternalLoad),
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
    _validateSet(weightKg, reps);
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
    double? rir,
    int? durationSeconds,
    double? distanceMeters,
    String notes = '',
  }) async {
    _validateSet(state.currentWeightKg, state.currentReps, rpe: rpe, rir: rir);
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
        rir: Value(rir),
        durationSeconds: Value(durationSeconds),
        distanceMeters: Value(distanceMeters),
        notes: Value(notes),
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
      final allSets =
          await (_database.select(_database.workoutSetLogs)..where(
                (t) => t.sessionId.equals(session.id) & t.deletedAt.isNull(),
              ))
              .get();
      final remaining = <(int, int)>[];
      for (var i = 0; i < exercises.length; i++) {
        if (exercises[i].skipped) continue;
        final count = allSets
            .where((s) => s.sessionExerciseId == exercises[i].id)
            .length;
        if (count < exercises[i].targetWorkingSets) remaining.add((i, count));
      }
      final isComplete = remaining.isEmpty;
      final next =
          remaining
              .where((r) => r.$1 >= session.activeExerciseIndex)
              .firstOrNull ??
          remaining.firstOrNull;
      final nextExerciseIndex = next?.$1 ?? session.activeExerciseIndex;
      final nextSetIndex = next?.$2 ?? session.activeSetIndex;
      final nextExercise = exercises[nextExerciseIndex];
      final nextWeight = nextExerciseIndex == session.activeExerciseIndex
          ? session.currentWeightKg
          : nextExercise.targetWeightKg;
      final nextReps = nextExerciseIndex == session.activeExerciseIndex
          ? session.currentReps
          : nextExercise.targetReps;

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
          isExternalLoad: row.isExternalLoad,
        ),
    ];
    final plan = WorkoutPlan(
      id:
          version?.id ??
          const Uuid().v5(Namespace.url.value, 'session:${session.id}:plan'),
      planId:
          version?.planId ??
          const Uuid().v5(Namespace.url.value, 'session:${session.id}:plan'),
      version: version?.versionNumber ?? 1,
      name: session.name == 'Workout'
          ? (version?.name ?? 'Workout')
          : session.name,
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
            rir: row.rir,
            durationSeconds: row.durationSeconds,
            distanceMeters: row.distanceMeters,
            notes: row.notes,
            completedAt: row.completedAt,
          ),
      ],
      status: WorkoutSessionStatus.values.byName(session.status),
      restEndsAt: session.restEndsAt,
      completedDuration: session.completedAt == null
          ? null
          : Duration(
              seconds:
                  (session.completedAt!
                              .difference(session.startedAt)
                              .inSeconds -
                          session.pausedSeconds)
                      .clamp(0, 31536000),
            ),
      pausedAt: session.pausedAt,
      pausedDuration: Duration(seconds: session.pausedSeconds),
      pausedRestSeconds: session.pausedRestSeconds,
      notes: session.notes,
      skippedExerciseIds: exercises
          .where((e) => e.skipped)
          .map((e) => e.id)
          .toSet(),
    );
  }

  Future<WorkoutSession> _requiredSession(String id) async {
    if (userId != null) await ensureLocalAccountActive(_database, userId!);
    final session =
        await (_database.select(_database.workoutSessions)..where(
              (table) =>
                  table.id.equals(id) &
                  _owner(table.userId) &
                  table.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (session == null) {
      throw StateError('Workout session $id does not exist.');
    }
    return session;
  }

  void _requireActive(WorkoutSession session) {
    if (session.status != 'active' || session.pausedAt != null) {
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

  Future<void> _queueSessionUpsert(
    String sessionId,
    int revision,
    DateTime now,
  ) async {
    if (userId != null) {
      await _queueWorkoutSnapshot(sessionId);
      return;
    }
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
  }) async {
    if (userId != null) {
      if (entityType == 'workout_session') {
        await _queueWorkoutSnapshot(entityId);
      }
      return;
    }
    await _database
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
                    _owner(table.userId) &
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
    final row =
        await (_database.select(_database.syncOutboxEntries)..where(
              (table) =>
                  table.operationId.equals(operationId) & _owner(table.userId),
            ))
            .getSingle();
    await (_database.update(_database.syncOutboxEntries)..where(
          (table) =>
              table.operationId.equals(operationId) & _owner(table.userId),
        ))
        .write(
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
    await (_database.update(_database.syncOutboxEntries)..where(
          (table) =>
              table.operationId.equals(operationId) & _owner(table.userId),
        ))
        .write(
          SyncOutboxEntriesCompanion(
            status: const Value('synced'),
            lastAttemptAt: Value(now),
            lastError: const Value(null),
            updatedAt: Value(now),
          ),
        );
  }

  Future<List<WorkoutPlan>> listPlans() async {
    final roots = await (_database.select(
      _database.workoutPlans,
    )..where((t) => _owner(t.userId))).get();
    if (roots.isEmpty) return [];
    final versions =
        await (_database.select(_database.workoutPlanVersions)
              ..where((t) => t.planId.isIn(roots.map((r) => r.id)))
              ..orderBy([
                (t) => OrderingTerm.desc(t.scheduledDate),
                (t) => OrderingTerm.desc(t.versionNumber),
              ]))
            .get();
    final visible = <WorkoutPlanVersion>[];
    for (final version in versions) {
      final document = await documents?.get('plan', version.id);
      if (document?.deleted != true) visible.add(version);
    }
    return Future.wait(visible.map(_loadPlanVersion));
  }

  Stream<List<WorkoutPlan>> watchPlans() => _database
      .customSelect(
        'SELECT 1 FROM workout_plan_versions UNION ALL SELECT 1 FROM user_documents',
        readsFrom: {_database.workoutPlanVersions, _database.userDocuments},
      )
      .watch()
      .asyncMap((_) => listPlans());

  Future<void> savePlan(WorkoutPlan plan) => _database.transaction(() async {
    final inserted = await _savePlanRows(plan);
    if (inserted && documents != null) {
      await _queuePlanSnapshot(plan.id);
    }
  });

  Future<void> _queuePlanSnapshot(String id) async {
    final version = await (_database.select(
      _database.workoutPlanVersions,
    )..where((row) => row.id.equals(id))).getSingle();
    final persisted = await _loadPlanVersion(version);
    await documents!.put('plan', id, planPayload(persisted));
  }

  Future<bool> _savePlanRows(WorkoutPlan plan) async {
    if (userId != null) await ensureLocalAccountActive(_database, userId!);
    if (plan.exercises.isEmpty ||
        plan.exercises.length > 60 ||
        plan.name.trim().isEmpty) {
      throw ArgumentError('A workout needs a name and 1–60 exercises.');
    }
    for (final e in plan.exercises) {
      _validateExercise(e);
    }
    final root = await (_database.select(
      _database.workoutPlans,
    )..where((t) => t.id.equals(plan.planId))).getSingleOrNull();
    if (root != null && root.userId != userId) {
      throw StateError('Plan belongs to another account.');
    }
    final existing = await (_database.select(
      _database.workoutPlanVersions,
    )..where((t) => t.id.equals(plan.id))).getSingleOrNull();
    if (existing != null) {
      if (existing.planId != plan.planId) {
        throw StateError('Plan version identity cannot change.');
      }
      return false;
    }
    final now = _clock();
    await _database
        .into(_database.workoutPlans)
        .insert(
          WorkoutPlansCompanion.insert(
            id: plan.planId,
            userId: Value(userId),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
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
      final e = plan.exercises[index];
      await _ensureCatalog(e);
      // A plan version owns fresh prescription IDs; session snapshots retain
      // their own independent IDs even when a routine is duplicated.
      final prescriptionId = const Uuid().v5(
        Namespace.url.value,
        '${plan.id}:$index',
      );
      await _database
          .into(_database.workoutPlanExercises)
          .insert(
            WorkoutPlanExercisesCompanion.insert(
              id: prescriptionId,
              planVersionId: plan.id,
              exerciseDefinitionId: _definitionIdFor(e.id),
              exerciseCatalogId: e.id,
              position: index,
              nameSnapshot: e.name,
              targetWorkingSets: e.targetSets,
              targetReps: e.targetReps,
              targetWeightKg: e.targetWeightKg,
              restSeconds: e.restDuration.inSeconds,
              progressionIncrementKg: e.progressionIncrementKg,
              createdAt: now,
            ),
          );
    }
    return true;
  }

  Future<void> _ensureCatalog(ExercisePrescription e) async {
    final now = _clock();
    await _database
        .into(_database.exerciseCatalogEntries)
        .insert(
          ExerciseCatalogEntriesCompanion.insert(
            id: e.id,
            canonicalName: e.name,
            primaryMuscleGroup: 'unspecified',
            equipment: 'unspecified',
            usesExternalLoad: Value(e.isExternalLoad),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    final definition =
        await (_database.select(_database.exerciseDefinitions)..where(
              (t) =>
                  t.catalogEntryId.equals(e.id) & t.definitionVersion.equals(1),
            ))
            .getSingleOrNull();
    if (definition == null) {
      await _database
          .into(_database.exerciseDefinitions)
          .insert(
            ExerciseDefinitionsCompanion.insert(
              id: _definitionIdFor(e.id),
              catalogEntryId: e.id,
              definitionVersion: 1,
              displayName: e.name,
              createdAt: now,
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  Future<List<WorkoutSessionState>> history({
    bool includeActive = false,
  }) async {
    final rows =
        await (_database.select(_database.workoutSessions)
              ..where(
                (t) =>
                    _owner(t.userId) &
                    t.deletedAt.isNull() &
                    (includeActive
                        ? const Constant(true)
                        : t.status.isNotIn(['active'])),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
            .get();
    return Future.wait(rows.map((r) => _loadSession(r.id)));
  }

  Stream<List<WorkoutSessionState>> watchHistory({
    bool includeActive = false,
  }) =>
      (_database.select(_database.workoutSessions)
            ..where((t) => _owner(t.userId)))
          .watch()
          .asyncMap((_) => history(includeActive: includeActive));
  Future<WorkoutSessionState> loadSession(String id) => _loadSession(id);

  Future<WorkoutSessionState> finishSession(WorkoutSessionState state) =>
      _finish(state, 'completed');
  Future<WorkoutSessionState> abandonSession(WorkoutSessionState state) =>
      _finish(state, 'abandoned');
  Future<WorkoutSessionState> _finish(
    WorkoutSessionState state,
    String status,
  ) async {
    await _database.transaction(() async {
      final row = await _requiredSession(state.sessionId);
      if (row.status != 'active') return;
      final now = _clock();
      final paused =
          row.pausedSeconds +
          (row.pausedAt == null
              ? 0
              : now.difference(row.pausedAt!).inSeconds.clamp(0, 31536000));
      await (_database.update(
        _database.workoutSessions,
      )..where((t) => t.id.equals(row.id))).write(
        WorkoutSessionsCompanion(
          status: Value(status),
          completedAt: Value(now),
          restEndsAt: const Value(null),
          pausedAt: const Value(null),
          pausedRestSeconds: const Value(null),
          pausedSeconds: Value(paused),
          revision: Value(row.revision + 1),
          clientUpdatedAt: Value(now),
        ),
      );
      await _queueSessionUpsert(row.id, row.revision + 1, now);
    });
    return _loadSession(state.sessionId);
  }

  Future<void> deleteSession(String id) => _database.transaction(() async {
    final row = await _requiredSession(id);
    final now = _clock();
    await (_database.update(
      _database.workoutSessions,
    )..where((t) => t.id.equals(id))).write(
      WorkoutSessionsCompanion(
        deletedAt: Value(now),
        revision: Value(row.revision + 1),
        clientUpdatedAt: Value(now),
      ),
    );
    if (documents != null) {
      await documents!.delete('workout', id);
    } else {
      await _queueOperation(
        entityType: 'workout_session',
        entityId: id,
        entityRevision: row.revision + 1,
        operationKind: 'delete',
        payload: {'id': id, 'deleted_at': now.toUtc().toIso8601String()},
        now: now,
      );
    }
  });

  Future<WorkoutSessionState> editLoggedSet(
    String sessionId,
    String setId, {
    double? weightKg,
    int? reps,
    double? rpe,
    double? rir,
    WorkoutSetType? setType,
    bool clearEffort = false,
    int? durationSeconds,
    double? distanceMeters,
    String? notes,
  }) async {
    await _database.transaction(() async {
      final session = await _requiredSession(sessionId);
      final row =
          await (_database.select(_database.workoutSetLogs)..where(
                (t) =>
                    t.id.equals(setId) &
                    t.sessionId.equals(sessionId) &
                    t.deletedAt.isNull(),
              ))
              .getSingle();
      _validateSet(
        weightKg ?? row.actualWeightKg,
        reps ?? row.actualReps,
        rpe: rpe,
        rir: rir,
      );
      final now = _clock();
      await (_database.update(
        _database.workoutSetLogs,
      )..where((t) => t.id.equals(setId))).write(
        WorkoutSetLogsCompanion(
          actualWeightKg: Value(weightKg ?? row.actualWeightKg),
          actualReps: Value(reps ?? row.actualReps),
          rpe: rpe == null && !clearEffort ? const Value.absent() : Value(rpe),
          rir: rir == null && !clearEffort ? const Value.absent() : Value(rir),
          setType: Value(setType?.name ?? row.setType),
          durationSeconds: durationSeconds == null
              ? const Value.absent()
              : Value(durationSeconds),
          distanceMeters: distanceMeters == null
              ? const Value.absent()
              : Value(distanceMeters),
          notes: notes == null ? const Value.absent() : Value(notes),
          revision: Value(row.revision + 1),
          clientUpdatedAt: Value(now),
        ),
      );
      await _bumpSession(session, now);
    });
    return _loadSession(sessionId);
  }

  Future<WorkoutSessionState> deleteLoggedSet(
    String sessionId,
    String setId,
  ) async {
    await _database.transaction(() async {
      final session = await _requiredSession(sessionId);
      final row =
          await (_database.select(_database.workoutSetLogs)..where(
                (t) => t.id.equals(setId) & t.sessionId.equals(sessionId),
              ))
              .getSingle();
      if (row.deletedAt != null) return;
      final now = _clock();
      await (_database.update(
        _database.workoutSetLogs,
      )..where((t) => t.id.equals(setId))).write(
        WorkoutSetLogsCompanion(
          deletedAt: Value(now),
          revision: Value(row.revision + 1),
          clientUpdatedAt: Value(now),
        ),
      );
      await _bumpSession(session, now);
    });
    return _loadSession(sessionId);
  }

  Future<void> _bumpSession(WorkoutSession row, DateTime now) async {
    await (_database.update(
      _database.workoutSessions,
    )..where((t) => t.id.equals(row.id))).write(
      WorkoutSessionsCompanion(
        revision: Value(row.revision + 1),
        clientUpdatedAt: Value(now),
      ),
    );
    await _queueSessionUpsert(row.id, row.revision + 1, now);
  }

  Future<WorkoutSessionState> updateNotes(
    WorkoutSessionState state,
    String notes,
  ) async {
    if (notes.length > 2000) {
      throw ArgumentError('Keep notes under 2000 characters.');
    }
    return _changeSession(
      state,
      (row, now) => WorkoutSessionsCompanion(notes: Value(notes)),
    );
  }

  Future<WorkoutSessionState> pauseSession(WorkoutSessionState state) async {
    return _changeSession(state, (row, now) {
      if (row.status != 'active' || row.pausedAt != null) {
        return const WorkoutSessionsCompanion();
      }
      return WorkoutSessionsCompanion(
        pausedAt: Value(now),
        pausedRestSeconds: Value(
          row.restEndsAt?.difference(now).inSeconds.clamp(0, 3600),
        ),
        restEndsAt: const Value(null),
      );
    });
  }

  Future<WorkoutSessionState> resumeSession(WorkoutSessionState state) =>
      _changeSession(state, (row, now) {
        if (row.pausedAt == null) return const WorkoutSessionsCompanion();
        return WorkoutSessionsCompanion(
          pausedAt: const Value(null),
          pausedSeconds: Value(
            row.pausedSeconds +
                now.difference(row.pausedAt!).inSeconds.clamp(0, 31536000),
          ),
          restEndsAt: Value(
            row.pausedRestSeconds == null
                ? null
                : now.add(Duration(seconds: row.pausedRestSeconds!)),
          ),
          pausedRestSeconds: const Value(null),
        );
      });
  Future<WorkoutSessionState> setRest(
    WorkoutSessionState state,
    Duration? rest,
  ) => _changeSession(state, (row, now) {
    if (rest != null && (rest.inSeconds < 0 || rest.inSeconds > 3600)) {
      throw ArgumentError('Rest must be between 0 and 60 minutes.');
    }
    return WorkoutSessionsCompanion(
      restEndsAt: Value(
        row.pausedAt != null || rest == null ? null : now.add(rest),
      ),
      pausedRestSeconds: Value(row.pausedAt == null ? null : rest?.inSeconds),
    );
  });
  Future<WorkoutSessionState> _changeSession(
    WorkoutSessionState state,
    WorkoutSessionsCompanion Function(WorkoutSession, DateTime) change,
  ) async {
    await _database.transaction(() async {
      final row = await _requiredSession(state.sessionId);
      final now = _clock();
      await (_database.update(
        _database.workoutSessions,
      )..where((t) => t.id.equals(row.id))).write(change(row, now));
      await _bumpSession(row, now);
    });
    return _loadSession(state.sessionId);
  }

  Future<WorkoutSessionState> selectExercise(
    WorkoutSessionState state,
    int index,
  ) async {
    await _database.transaction(() async {
      final row = await _requiredSession(state.sessionId);
      _requireActive(row);
      final e = await _sessionExerciseAt(row.id, index);
      final sets =
          await (_database.select(_database.workoutSetLogs)..where(
                (t) => t.sessionExerciseId.equals(e.id) & t.deletedAt.isNull(),
              ))
              .get();
      final now = _clock();
      await (_database.update(
        _database.workoutSessions,
      )..where((t) => t.id.equals(row.id))).write(
        WorkoutSessionsCompanion(
          activeExerciseIndex: Value(index),
          activeSetIndex: Value(sets.length),
          currentWeightKg: Value(
            sets.lastOrNull?.actualWeightKg ?? e.targetWeightKg,
          ),
          currentReps: Value(sets.lastOrNull?.actualReps ?? e.targetReps),
        ),
      );
      await _bumpSession(row, now);
    });
    return _loadSession(state.sessionId);
  }

  Future<WorkoutSessionState> skipExercise(
    WorkoutSessionState state, {
    int? index,
  }) async {
    await _database.transaction(() async {
      final row = await _requiredSession(state.sessionId);
      _requireActive(row);
      final e = await _sessionExerciseAt(
        row.id,
        index ?? row.activeExerciseIndex,
      );
      await (_database.update(_database.sessionExercises)
            ..where((t) => t.id.equals(e.id)))
          .write(const SessionExercisesCompanion(skipped: Value(true)));
      final remaining =
          await (_database.select(_database.sessionExercises)
                ..where(
                  (t) => t.sessionId.equals(row.id) & t.skipped.equals(false),
                )
                ..orderBy([(t) => OrderingTerm.asc(t.position)]))
              .get();
      final sets = await (_database.select(
        _database.workoutSetLogs,
      )..where((t) => t.sessionId.equals(row.id) & t.deletedAt.isNull())).get();
      final next = remaining
          .where(
            (e) =>
                sets.where((s) => s.sessionExerciseId == e.id).length <
                e.targetWorkingSets,
          )
          .firstOrNull;
      final now = _clock();
      if (next == null) {
        await (_database.update(
          _database.workoutSessions,
        )..where((t) => t.id.equals(row.id))).write(
          WorkoutSessionsCompanion(
            status: const Value('completed'),
            completedAt: Value(now),
            restEndsAt: const Value(null),
          ),
        );
      } else {
        await (_database.update(
          _database.workoutSessions,
        )..where((t) => t.id.equals(row.id))).write(
          WorkoutSessionsCompanion(
            activeExerciseIndex: Value(next.position),
            activeSetIndex: Value(
              sets.where((s) => s.sessionExerciseId == next.id).length,
            ),
            currentWeightKg: Value(next.targetWeightKg),
            currentReps: Value(next.targetReps),
            restEndsAt: const Value(null),
          ),
        );
      }
      await _bumpSession(row, now);
    });
    return _loadSession(state.sessionId);
  }

  Future<WorkoutSessionState> replaceExercises(
    WorkoutSessionState state,
    List<ExercisePrescription> replacements,
  ) async {
    if (replacements.isEmpty || replacements.length > 60) {
      throw ArgumentError('Keep 1–60 exercises.');
    }
    for (final e in replacements) {
      _validateExercise(e);
    }
    await _database.transaction(() async {
      final session = await _requiredSession(state.sessionId);
      _requireActive(session);
      final existing = await (_database.select(
        _database.sessionExercises,
      )..where((t) => t.sessionId.equals(session.id))).get();
      final logs = await (_database.select(
        _database.workoutSetLogs,
      )..where((t) => t.sessionId.equals(session.id))).get();
      for (final row in existing) {
        final next = replacements
            .where((e) => e.prescriptionId == row.id)
            .firstOrNull;
        final completed = logs
            .where((s) => s.sessionExerciseId == row.id && s.deletedAt == null)
            .length;
        if (logs.any((s) => s.sessionExerciseId == row.id) &&
            (next == null || next.id != row.exerciseCatalogId)) {
          throw StateError(
            'An exercise with saved sets must be retained. Skip it and add its substitute.',
          );
        }
        if (next != null && next.targetSets < completed) {
          throw StateError('Target sets cannot be less than saved sets.');
        }
        await (_database.update(
          _database.sessionExercises,
        )..where((t) => t.id.equals(row.id))).write(
          SessionExercisesCompanion(position: Value(-row.position - 1)),
        );
      }
      final now = _clock();
      for (var i = 0; i < replacements.length; i++) {
        final e = replacements[i];
        await _ensureCatalog(e);
        final old = existing.where((r) => r.id == e.prescriptionId).firstOrNull;
        final id = old?.id ?? _idGenerator.next();
        await _database
            .into(_database.sessionExercises)
            .insertOnConflictUpdate(
              SessionExercisesCompanion.insert(
                id: id,
                sessionId: session.id,
                exerciseCatalogId: e.id,
                position: i,
                nameSnapshot: e.name,
                targetWorkingSets: e.targetSets,
                targetReps: e.targetReps,
                targetWeightKg: e.targetWeightKg,
                restSeconds: e.restDuration.inSeconds,
                progressionIncrementKg: e.progressionIncrementKg,
                createdAt: old?.createdAt ?? now,
                isExternalLoad: Value(e.isExternalLoad),
                skipped: Value(old?.skipped ?? false),
                revision: Value((old?.revision ?? 0) + 1),
              ),
            );
      }
      for (final old in existing) {
        if (!replacements.any((e) => e.prescriptionId == old.id)) {
          await (_database.delete(
            _database.sessionExercises,
          )..where((t) => t.id.equals(old.id))).go();
        }
      }
      final oldActive = existing
          .where((e) => e.position == session.activeExerciseIndex)
          .firstOrNull;
      var active = replacements.indexWhere(
        (e) => e.prescriptionId == oldActive?.id,
      );
      if (active < 0) active = 0;
      final e = await _sessionExerciseAt(session.id, active);
      await (_database.update(
        _database.workoutSessions,
      )..where((t) => t.id.equals(session.id))).write(
        WorkoutSessionsCompanion(
          activeExerciseIndex: Value(active),
          activeSetIndex: Value(
            logs
                .where(
                  (s) => s.sessionExerciseId == e.id && s.deletedAt == null,
                )
                .length,
          ),
          currentWeightKg: Value(e.targetWeightKg),
          currentReps: Value(e.targetReps),
        ),
      );
      await _bumpSession(session, now);
    });
    return _loadSession(state.sessionId);
  }

  /// Projects a validated cloud snapshot without creating another outbox write.
  /// The caller commits this together with its document revision and cursor.
  Future<void> projectRemote(
    RemoteSyncRecord record, {
    required bool explicitChoice,
  }) => _database.transaction(
    () => _projectRemote(record, explicitChoice: explicitChoice),
  );

  Future<void> _projectRemote(
    RemoteSyncRecord record, {
    required bool explicitChoice,
  }) async {
    if (userId == null) {
      throw StateError('Sign in before restoring cloud data.');
    }
    await ensureLocalAccountActive(_database, userId!);
    if (!SnapshotReader.uuid.hasMatch(record.id)) {
      throw const FormatException('Invalid snapshot ID.');
    }
    if (!record.deleted) {
      if (record.kind == 'settings') AppPreferences.fromJson(record.payload);
      if (record.kind == 'body') BodyMeasurement.fromJson(record.payload);
      if (record.kind == 'custom_exercise') {
        final definition = catalog.ExerciseDefinition.fromJson(
          record.payload,
          isCustom: true,
        );
        if (definition.id != record.id) {
          throw const FormatException('Mismatched custom exercise ID.');
        }
      }
    }
    if (record.kind == 'plan') {
      if (record.deleted) {
        return; // Retain immutable snapshots referenced by history.
      }
      final plan = SnapshotReader(record.payload).plan();
      if (plan.id != record.id) {
        throw const FormatException('Mismatched plan identity.');
      }
      await _savePlanRows(plan);
      return;
    }
    if (record.kind != 'workout') return;
    final current = await (_database.select(
      _database.workoutSessions,
    )..where((t) => t.id.equals(record.id))).getSingleOrNull();
    if (current != null && current.userId != userId) {
      throw StateError('Snapshot identity belongs to another account.');
    }
    if (!explicitChoice && current?.status == 'active') {
      throw DocumentConflict(record.kind, record.id);
    }
    if (record.deleted) {
      if (current != null) {
        await (_database.update(_database.workoutSessions)
              ..where((t) => t.id.equals(record.id) & t.userId.equals(userId!)))
            .write(WorkoutSessionsCompanion(deletedAt: Value(_clock())));
      }
      return;
    }
    final reader = SnapshotReader(record.payload);
    if (reader.id('id') != record.id) {
      throw const FormatException('Mismatched workout identity.');
    }
    final status = reader.text('status');
    if (!['active', 'completed', 'abandoned'].contains(status)) {
      throw const FormatException('Invalid workout status.');
    }

    if (['completed', 'abandoned'].contains(current?.status) &&
        status == 'active') {
      throw const FormatException(
        'Completed workouts cannot reopen from a cloud update.',
      );
    }
    if (status == 'active') {
      final otherActive =
          await (_database.select(_database.workoutSessions)
                ..where(
                  (t) =>
                      _owner(t.userId) &
                      t.status.equals('active') &
                      t.deletedAt.isNull() &
                      t.id.equals(record.id).not(),
                )
                ..limit(1))
              .getSingleOrNull();
      if (otherActive != null) throw DocumentConflict(record.kind, record.id);
    }
    final exercises = reader.rows('exercises', max: 60);
    if (exercises.isEmpty) {
      throw const FormatException('Empty workout snapshot.');
    }
    final ids = <String>{};
    for (var i = 0; i < exercises.length; i++) {
      final e = exercises[i];
      if (!ids.add(e.id('id')) || e.integer('position', max: 59) != i) {
        throw const FormatException('Invalid exercise order.');
      }
      final collision = await (_database.select(
        _database.sessionExercises,
      )..where((t) => t.id.equals(e.id('id')))).getSingleOrNull();
      if (collision != null && collision.sessionId != record.id) {
        throw StateError('Exercise identity belongs to another session.');
      }
      await _ensureCatalog(e.exercise());
    }
    final sets = reader.rows('sets');
    final setIds = <String>{};
    for (final set in sets) {
      if (!setIds.add(set.id('id')) ||
          !ids.contains(set.id('session_exercise_id')) ||
          !exercises.any(
            (e) =>
                e.id('id') == set.id('session_exercise_id') &&
                e.id('exercise_id') == set.id('exercise_id'),
          )) {
        throw const FormatException('Invalid set relationship.');
      }
      final collision = await (_database.select(
        _database.workoutSetLogs,
      )..where((t) => t.id.equals(set.id('id')))).getSingleOrNull();
      if (collision != null && collision.sessionId != record.id) {
        throw StateError('Set identity belongs to another session.');
      }
      WorkoutSetType.values.byName(set.text('set_type'));
      _validateSet(
        set.number('weight_kg', max: 1500).toDouble(),
        set.integer('reps', max: 999),
        rpe: (set.json['rpe'] as num?)?.toDouble(),
        rir: (set.json['rir'] as num?)?.toDouble(),
      );
      set.date('completed_at');
      set.integer('set_number', min: 1, max: 100);
    }
    final started = reader.date('started_at');
    final completed = reader.optionalDate('completed_at');
    if (status != 'active' &&
        (completed == null || completed.isBefore(started))) {
      throw const FormatException('Invalid completion time.');
    }
    final now = _clock();
    String? linkedVersion;
    final versionId = reader.json['plan_version_id'];
    if (versionId is String) {
      final version = await (_database.select(
        _database.workoutPlanVersions,
      )..where((t) => t.id.equals(versionId))).getSingleOrNull();
      if (version != null) {
        final root =
            await (_database.select(
                  _database.workoutPlans,
                )..where((t) => t.id.equals(version.planId) & _owner(t.userId)))
                .getSingleOrNull();
        if (root != null) linkedVersion = versionId;
      }
    }
    await _database
        .into(_database.workoutSessions)
        .insertOnConflictUpdate(
          WorkoutSessionsCompanion.insert(
            id: record.id,
            userId: Value(userId),
            name: Value(reader.text('name')),
            notes: Value(reader.text('notes', fallback: '', max: 2000)),
            planVersionId: Value(linkedVersion),
            status: status,
            startedAt: started,
            completedAt: Value(completed),
            timezoneOffsetMinutes: reader.integer(
              'timezone_offset_minutes',
              fallback: 0,
              min: -840,
              max: 840,
            ),
            activeExerciseIndex: Value(
              reader.integer(
                'active_exercise_index',
                fallback: 0,
                max: exercises.length - 1,
              ),
            ),
            activeSetIndex: Value(
              reader.integer('active_set_index', fallback: 0, max: 100),
            ),
            currentWeightKg: reader
                .number('current_weight_kg', fallback: 0, max: 1500)
                .toDouble(),
            currentReps: reader.integer('current_reps', fallback: 8, max: 999),
            restEndsAt: Value(reader.optionalDate('rest_ends_at')),
            pausedAt: Value(reader.optionalDate('paused_at')),
            pausedSeconds: Value(
              reader.integer('paused_seconds', fallback: 0, max: 31536000),
            ),
            pausedRestSeconds: Value(
              reader.json['paused_rest_seconds'] == null
                  ? null
                  : reader.integer('paused_rest_seconds', max: 3600),
            ),
            revision: Value((current?.revision ?? 0) + 1),
            clientUpdatedAt: now,
            deletedAt: const Value(null),
          ),
        );
    await (_database.delete(
      _database.workoutSetLogs,
    )..where((t) => t.sessionId.equals(record.id))).go();
    await (_database.delete(
      _database.sessionExercises,
    )..where((t) => t.sessionId.equals(record.id))).go();
    for (final row in exercises) {
      final e = row.exercise();
      await _database
          .into(_database.sessionExercises)
          .insert(
            SessionExercisesCompanion.insert(
              id: e.prescriptionId!,
              sessionId: record.id,
              exerciseCatalogId: e.id,
              position: row.integer('position'),
              nameSnapshot: e.name,
              targetWorkingSets: e.targetSets,
              targetReps: e.targetReps,
              targetWeightKg: e.targetWeightKg,
              restSeconds: e.restDuration.inSeconds,
              progressionIncrementKg: e.progressionIncrementKg,
              createdAt: now,
              isExternalLoad: Value(e.isExternalLoad),
              skipped: Value(row.flag('skipped')),
            ),
          );
    }
    for (final row in sets) {
      await _database
          .into(_database.workoutSetLogs)
          .insert(
            WorkoutSetLogsCompanion.insert(
              id: row.id('id'),
              sessionId: record.id,
              sessionExerciseId: row.id('session_exercise_id'),
              exerciseCatalogId: row.id('exercise_id'),
              setNumber: row.integer('set_number', min: 1, max: 100),
              setType: row.text('set_type'),
              targetWeightKg: row
                  .number('target_weight_kg', fallback: 0, max: 1500)
                  .toDouble(),
              targetReps: row.integer('target_reps', fallback: 0, max: 999),
              actualWeightKg: row.number('weight_kg', max: 1500).toDouble(),
              actualReps: row.integer('reps', max: 999),
              rpe: Value((row.json['rpe'] as num?)?.toDouble()),
              rir: Value((row.json['rir'] as num?)?.toDouble()),
              durationSeconds: Value(
                row.json['duration_seconds'] == null
                    ? null
                    : row.integer('duration_seconds', max: 86400),
              ),
              distanceMeters: Value(
                row.json['distance_meters'] == null
                    ? null
                    : row.number('distance_meters', max: 1000000).toDouble(),
              ),
              notes: Value(row.text('notes', fallback: '', max: 2000)),
              completedAt: row.date('completed_at'),
              deletedAt: Value(row.optionalDate('deleted_at')),
              clientUpdatedAt: now,
            ),
          );
    }
  }

  Future<Map<String, dynamic>> exportData() async => {
    'schema_version': 1,
    'exported_at': _clock().toUtc().toIso8601String(),
    'plans': [for (final p in await listPlans()) planPayload(p)],
    'workouts': [
      for (final s in await history(includeActive: true))
        await sessionPayload(s.sessionId),
    ],
  };

  static Map<String, dynamic> planPayload(WorkoutPlan p) => {
    'id': p.id,
    'plan_id': p.planId,
    'version': p.version,
    'name': p.name,
    'focus': p.focus,
    'scheduled_date': p.scheduledDate.toUtc().toIso8601String(),
    'estimated_seconds': p.estimatedDuration.inSeconds,
    'exercises': [
      for (var i = 0; i < p.exercises.length; i++)
        _exercisePayload(p.exercises[i], i),
    ],
  };
  static Map<String, dynamic> _exercisePayload(
    ExercisePrescription e,
    int i,
  ) => {
    'id':
        e.prescriptionId ?? const Uuid().v5(Namespace.url.value, '${e.id}:$i'),
    'exercise_id': e.id,
    'name': e.name,
    'position': i,
    'target_sets': e.targetSets,
    'target_reps': e.targetReps,
    'target_weight_kg': e.targetWeightKg,
    'rest_seconds': e.restDuration.inSeconds,
    'increment_kg': e.progressionIncrementKg,
    'external_load': e.isExternalLoad,
  };

  Future<Map<String, dynamic>> sessionPayload(String id) async {
    final s = await _requiredSession(id);
    final es =
        await (_database.select(_database.sessionExercises)
              ..where((t) => t.sessionId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    final sets = await (_database.select(
      _database.workoutSetLogs,
    )..where((t) => t.sessionId.equals(id))).get();
    return {
      'id': s.id,
      'name': s.name,
      'plan_version_id': s.planVersionId,
      'timezone_offset_minutes': s.timezoneOffsetMinutes,
      'status': s.status,
      'started_at': s.startedAt.toUtc().toIso8601String(),
      'completed_at': s.completedAt?.toUtc().toIso8601String(),
      'notes': s.notes,
      'active_exercise_index': s.activeExerciseIndex,
      'active_set_index': s.activeSetIndex,
      'current_weight_kg': s.currentWeightKg,
      'current_reps': s.currentReps,
      'rest_ends_at': s.restEndsAt?.toUtc().toIso8601String(),
      'paused_at': s.pausedAt?.toUtc().toIso8601String(),
      'paused_seconds': s.pausedSeconds,
      'paused_rest_seconds': s.pausedRestSeconds,
      'exercises': [
        for (final e in es)
          {
            'id': e.id,
            'exercise_id': e.exerciseCatalogId,
            'name': e.nameSnapshot,
            'position': e.position,
            'target_sets': e.targetWorkingSets,
            'target_reps': e.targetReps,
            'target_weight_kg': e.targetWeightKg,
            'rest_seconds': e.restSeconds,
            'increment_kg': e.progressionIncrementKg,
            'external_load': e.isExternalLoad,
            'skipped': e.skipped,
          },
      ],
      'sets': [
        for (final v in sets)
          {
            'id': v.id,
            'session_exercise_id': v.sessionExerciseId,
            'exercise_id': v.exerciseCatalogId,
            'set_number': v.setNumber,
            'set_type': v.setType,
            'weight_kg': v.actualWeightKg,
            'reps': v.actualReps,
            'target_weight_kg': v.targetWeightKg,
            'target_reps': v.targetReps,
            'rpe': v.rpe,
            'rir': v.rir,
            'duration_seconds': v.durationSeconds,
            'distance_meters': v.distanceMeters,
            'notes': v.notes,
            'completed_at': v.completedAt.toUtc().toIso8601String(),
            'deleted_at': v.deletedAt?.toUtc().toIso8601String(),
          },
      ],
    };
  }

  Future<void> _queueWorkoutSnapshot(String id) async {
    await documents!.put('workout', id, await sessionPayload(id));
  }

  static void _validateSet(
    double weight,
    int reps, {
    double? rpe,
    double? rir,
  }) {
    if (!weight.isFinite ||
        weight < 0 ||
        weight > 1500 ||
        reps < 0 ||
        reps > 999 ||
        rpe != null && (!rpe.isFinite || rpe < 1 || rpe > 10) ||
        rir != null && (!rir.isFinite || rir < 0 || rir > 10)) {
      throw ArgumentError('Invalid set values.');
    }
  }

  static void _validateExercise(ExercisePrescription e) {
    _validateSet(e.targetWeightKg, e.targetReps);
    if (e.name.trim().isEmpty ||
        e.targetSets < 1 ||
        e.targetSets > 30 ||
        e.restDuration.inSeconds < 0 ||
        e.restDuration.inSeconds > 3600 ||
        !e.progressionIncrementKg.isFinite ||
        e.progressionIncrementKg < 0) {
      throw ArgumentError('Invalid exercise targets.');
    }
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
