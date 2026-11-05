import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class ExerciseCatalogEntries extends Table {
  TextColumn get id => text()();
  TextColumn get canonicalName => text()();
  TextColumn get primaryMuscleGroup => text()();
  TextColumn get equipment => text()();
  BoolColumn get usesExternalLoad =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get revision => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ExerciseDefinitions extends Table {
  TextColumn get id => text()();
  TextColumn get catalogEntryId => text().references(
    ExerciseCatalogEntries,
    #id,
    onDelete: KeyAction.restrict,
  )();
  IntColumn get definitionVersion => integer()();
  TextColumn get displayName => text()();
  TextColumn get instructions => text().nullable()();
  TextColumn get availableIncrementsJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get revision => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {catalogEntryId, definitionVersion},
  ];
}

class WorkoutPlans extends Table {
  TextColumn get userId => text().nullable()();
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get revision => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class WorkoutPlanVersions extends Table {
  TextColumn get id => text()();
  TextColumn get planId =>
      text().references(WorkoutPlans, #id, onDelete: KeyAction.cascade)();
  IntColumn get versionNumber => integer()();
  TextColumn get name => text()();
  TextColumn get focus => text()();
  DateTimeColumn get scheduledDate => dateTime()();
  IntColumn get estimatedDurationSeconds => integer()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get revision => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {planId, versionNumber},
  ];
}

class WorkoutPlanExercises extends Table {
  TextColumn get id => text()();
  TextColumn get planVersionId => text().references(
    WorkoutPlanVersions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get exerciseDefinitionId => text().references(
    ExerciseDefinitions,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get exerciseCatalogId => text().references(
    ExerciseCatalogEntries,
    #id,
    onDelete: KeyAction.restrict,
  )();
  IntColumn get position => integer()();
  TextColumn get nameSnapshot => text()();
  IntColumn get targetWorkingSets => integer()();
  IntColumn get targetReps => integer()();
  RealColumn get targetWeightKg => real()();
  IntColumn get restSeconds => integer()();
  RealColumn get progressionIncrementKg => real()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get revision => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {planVersionId, position},
  ];
}

class WorkoutSessions extends Table {
  TextColumn get userId => text().nullable()();
  TextColumn get name => text().withDefault(const Constant('Workout'))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get pausedAt => dateTime().nullable()();
  IntColumn get pausedSeconds => integer().withDefault(const Constant(0))();
  IntColumn get pausedRestSeconds => integer().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get id => text()();
  TextColumn get planVersionId => text().nullable().references(
    WorkoutPlanVersions,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get status => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get timezoneOffsetMinutes => integer()();
  IntColumn get activeExerciseIndex =>
      integer().withDefault(const Constant(0))();
  IntColumn get activeSetIndex => integer().withDefault(const Constant(0))();
  RealColumn get currentWeightKg => real()();
  IntColumn get currentReps => integer()();
  DateTimeColumn get restEndsAt => dateTime().nullable()();
  DateTimeColumn get clientUpdatedAt => dateTime()();
  IntColumn get revision => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SessionExercises extends Table {
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();
  BoolColumn get isExternalLoad =>
      boolean().withDefault(const Constant(true))();
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get planExerciseId => text().nullable().references(
    WorkoutPlanExercises,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get exerciseCatalogId => text().references(
    ExerciseCatalogEntries,
    #id,
    onDelete: KeyAction.restrict,
  )();
  IntColumn get position => integer()();
  TextColumn get nameSnapshot => text()();
  IntColumn get targetWorkingSets => integer()();
  IntColumn get targetReps => integer()();
  RealColumn get targetWeightKg => real()();
  IntColumn get restSeconds => integer()();
  RealColumn get progressionIncrementKg => real()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get revision => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sessionId, position},
  ];
}

class WorkoutSetLogs extends Table {
  RealColumn get rir => real().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  RealColumn get distanceMeters => real().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get sessionExerciseId =>
      text().references(SessionExercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseCatalogId => text().references(
    ExerciseCatalogEntries,
    #id,
    onDelete: KeyAction.restrict,
  )();
  IntColumn get setNumber => integer()();
  TextColumn get setType => text()();
  RealColumn get targetWeightKg => real()();
  IntColumn get targetReps => integer()();
  RealColumn get actualWeightKg => real()();
  IntColumn get actualReps => integer()();
  RealColumn get rpe => real().nullable()();
  DateTimeColumn get completedAt => dateTime()();
  DateTimeColumn get clientUpdatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sessionExerciseId, setType, setNumber},
  ];
}

class SyncOutboxEntries extends Table {
  IntColumn get baseRemoteRevision => integer().nullable()();
  TextColumn get userId => text().nullable()();
  TextColumn get operationId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  IntColumn get entityRevision => integer()();
  TextColumn get operationKind => text()();
  TextColumn get payloadJson => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {operationId};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {entityType, entityId, entityRevision, operationKind},
  ];
}

class LocalOnboardingDrafts extends Table {
  TextColumn get userId => text()();
  TextColumn get payloadJson => text()();
  IntColumn get step => integer().withDefault(const Constant(0))();
  IntColumn get localRevision => integer().withDefault(const Constant(0))();
  IntColumn get syncedLocalRevision =>
      integer().withDefault(const Constant(0))();
  IntColumn get remoteRevision => integer().withDefault(const Constant(0))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {userId};
}

class UserDocuments extends Table {
  TextColumn get userId => text()();
  TextColumn get kind => text()();
  TextColumn get id => text()();
  TextColumn get payloadJson => text()();
  IntColumn get revision => integer().withDefault(const Constant(1))();
  IntColumn get syncedRevision => integer().withDefault(const Constant(0))();
  IntColumn get remoteRevision => integer().withDefault(const Constant(0))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();
  @override
  Set<Column<Object>> get primaryKey => {userId, kind, id};
}

/// Local sync metadata is never exported or sent as a user document.
class LocalSyncStates extends Table {
  TextColumn get userId => text()();
  IntColumn get cursor => integer().withDefault(const Constant(0))();
  BoolColumn get blocked => boolean().withDefault(const Constant(false))();
  @override
  Set<Column<Object>> get primaryKey => {userId};
}

@DriftDatabase(
  tables: [
    ExerciseCatalogEntries,
    ExerciseDefinitions,
    WorkoutPlans,
    WorkoutPlanVersions,
    WorkoutPlanExercises,
    WorkoutSessions,
    SessionExercises,
    WorkoutSetLogs,
    SyncOutboxEntries,
    LocalOnboardingDrafts,
    UserDocuments,
    LocalSyncStates,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'liftflow'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(syncOutboxEntries);
      }
      if (from < 3) {
        await migrator.createTable(localOnboardingDrafts);
      }
      if (from < 4) {
        await _addColumnIfMissing(
          'workoutPlans',
          'userId',
          () => migrator.addColumn(workoutPlans, workoutPlans.userId),
        );
        await _addColumnIfMissing(
          'workoutSessions',
          'userId',
          () => migrator.addColumn(workoutSessions, workoutSessions.userId),
        );
        await _addColumnIfMissing(
          'workoutSessions',
          'name',
          () => migrator.addColumn(workoutSessions, workoutSessions.name),
        );
        await _addColumnIfMissing(
          'workoutSessions',
          'notes',
          () => migrator.addColumn(workoutSessions, workoutSessions.notes),
        );
        await _addColumnIfMissing(
          'workoutSessions',
          'pausedAt',
          () => migrator.addColumn(workoutSessions, workoutSessions.pausedAt),
        );
        await _addColumnIfMissing(
          'workoutSessions',
          'pausedSeconds',
          () => migrator.addColumn(
            workoutSessions,
            workoutSessions.pausedSeconds,
          ),
        );
        await _addColumnIfMissing(
          'workoutSessions',
          'pausedRestSeconds',
          () => migrator.addColumn(
            workoutSessions,
            workoutSessions.pausedRestSeconds,
          ),
        );
        await _addColumnIfMissing(
          'workoutSessions',
          'deletedAt',
          () => migrator.addColumn(workoutSessions, workoutSessions.deletedAt),
        );
        await _addColumnIfMissing(
          'sessionExercises',
          'skipped',
          () => migrator.addColumn(sessionExercises, sessionExercises.skipped),
        );
        await _addColumnIfMissing(
          'sessionExercises',
          'isExternalLoad',
          () => migrator.addColumn(
            sessionExercises,
            sessionExercises.isExternalLoad,
          ),
        );
        await _addColumnIfMissing(
          'workoutSetLogs',
          'rir',
          () => migrator.addColumn(workoutSetLogs, workoutSetLogs.rir),
        );
        await _addColumnIfMissing(
          'workoutSetLogs',
          'durationSeconds',
          () => migrator.addColumn(
            workoutSetLogs,
            workoutSetLogs.durationSeconds,
          ),
        );
        await _addColumnIfMissing(
          'workoutSetLogs',
          'distanceMeters',
          () =>
              migrator.addColumn(workoutSetLogs, workoutSetLogs.distanceMeters),
        );
        await _addColumnIfMissing(
          'workoutSetLogs',
          'notes',
          () => migrator.addColumn(workoutSetLogs, workoutSetLogs.notes),
        );
        await _addColumnIfMissing(
          'syncOutboxEntries',
          'userId',
          () => migrator.addColumn(syncOutboxEntries, syncOutboxEntries.userId),
        );
        final existing = await customSelect(
          "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'user_documents'",
        ).getSingleOrNull();
        if (existing == null) await migrator.createTable(userDocuments);
      }
      if (from < 5) {
        await _addColumnIfMissing(
          'syncOutboxEntries',
          'baseRemoteRevision',
          () => migrator.addColumn(
            syncOutboxEntries,
            syncOutboxEntries.baseRemoteRevision,
          ),
        );
        final exists = await customSelect(
          "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'local_sync_states'",
        ).getSingleOrNull();
        if (exists == null) await migrator.createTable(localSyncStates);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
  // Older databases can lack the outbox altogether. In that case it is
  // created with today's schema before the later upgrade steps run.
  Future<void> _addColumnIfMissing(
    String table,
    String column,
    Future<void> Function() add,
  ) async {
    final tableName = table.replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) => '_${match[0]!.toLowerCase()}',
    );
    final columnName = column.replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) => '_${match[0]!.toLowerCase()}',
    );
    final existing = await customSelect('PRAGMA table_info("$tableName")')
        .get();
    if (!existing.any((row) => row.read<String>('name') == columnName)) {
      await add();
    }
  }
}
