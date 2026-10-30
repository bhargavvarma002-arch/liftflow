import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/core/database/app_database.dart';

void main() {
  test('upgrades a populated Phase 2 SQLite file without changing workouts', () async {
    final directory = await Directory.systemTemp.createTemp('liftflow-v2-v3-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}${Platform.pathSeparator}v2.sqlite');
    final fixture = _Phase2Fixture(NativeDatabase(file));
    await fixture.customSelect('SELECT 1').getSingle();
    expect(
      (await fixture.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      2,
    );
    final originalRows = <String, List<Map<String, dynamic>>>{};
    for (final table in _preservedTables) {
      originalRows[table] =
          (await fixture.customSelect('SELECT * FROM $table').get())
              .map((row) => row.data)
              .toList();
    }
    await fixture.close();

    final database = AppDatabase.forTesting(NativeDatabase(file));
    try {
      expect(
        (await database.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        4,
      );
      for (final table in _preservedTables) {
        final rows = await database.customSelect('SELECT * FROM $table').get();
        expect(
          rows
              .map(
                (row) => Map.fromEntries(
                  row.data.entries.where(
                    (entry) =>
                        originalRows[table]!.first.containsKey(entry.key),
                  ),
                ),
              )
              .toList(),
          originalRows[table],
          reason: 'Phase 3 must preserve every existing $table value',
        );
      }
      expect(
        await database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );

      await database.customStatement('''
        INSERT INTO local_onboarding_drafts(user_id, payload_json, updated_at)
        VALUES ('account-a', '{"goal":"strength"}', 1793232000)
      ''');
      final draft = await database
          .customSelect('SELECT * FROM local_onboarding_drafts')
          .getSingle();
      expect(draft.read<String>('user_id'), 'account-a');
      expect(draft.read<int>('step'), 0);
      expect(draft.read<int>('local_revision'), 0);
      expect(draft.read<int>('synced_local_revision'), 0);
      expect(draft.read<int>('remote_revision'), 0);
      expect(draft.data['completed_at'], isNull);
    } finally {
      await database.close();
    }

    // Reopening an already upgraded file must not reset drafts or workout data.
    final reopened = AppDatabase.forTesting(NativeDatabase(file));
    try {
      expect(
        (await reopened
                .customSelect('SELECT * FROM local_onboarding_drafts')
                .get())
            .length,
        1,
      );
      for (final table in _preservedTables) {
        final rows = await reopened.customSelect('SELECT * FROM $table').get();
        expect(
          rows
              .map(
                (row) => Map.fromEntries(
                  row.data.entries.where(
                    (entry) =>
                        originalRows[table]!.first.containsKey(entry.key),
                  ),
                ),
              )
              .toList(),
          originalRows[table],
        );
      }
    } finally {
      await reopened.close();
    }
  });
}

const _preservedTables = [
  'workout_sessions',
  'session_exercises',
  'workout_set_logs',
  'sync_outbox_entries',
];

// Frozen Phase 2 schema: deliberately independent of AppDatabase.createAll().
// This opens as user_version 2 before the production v3 migration is exercised.
class _Phase2Fixture extends GeneratedDatabase {
  _Phase2Fixture(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      for (final statement in _phase2Schema) {
        await customStatement(statement);
      }
      for (final statement in _phase2Data) {
        await customStatement(statement);
      }
    },
  );
}

const _phase2Schema = [
  '''CREATE TABLE exercise_catalog_entries (
    id TEXT NOT NULL PRIMARY KEY, canonical_name TEXT NOT NULL,
    primary_muscle_group TEXT NOT NULL, equipment TEXT NOT NULL,
    uses_external_load INTEGER NOT NULL DEFAULT 1,
    created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
    revision INTEGER NOT NULL DEFAULT 1)''',
  '''CREATE TABLE exercise_definitions (
    id TEXT NOT NULL PRIMARY KEY,
    catalog_entry_id TEXT NOT NULL REFERENCES exercise_catalog_entries(id) ON DELETE RESTRICT,
    definition_version INTEGER NOT NULL, display_name TEXT NOT NULL,
    instructions TEXT, available_increments_json TEXT, created_at INTEGER NOT NULL,
    revision INTEGER NOT NULL DEFAULT 1, UNIQUE(catalog_entry_id, definition_version))''',
  '''CREATE TABLE workout_plans (
    id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL, revision INTEGER NOT NULL DEFAULT 1)''',
  '''CREATE TABLE workout_plan_versions (
    id TEXT NOT NULL PRIMARY KEY,
    plan_id TEXT NOT NULL REFERENCES workout_plans(id) ON DELETE CASCADE,
    version_number INTEGER NOT NULL, name TEXT NOT NULL, focus TEXT NOT NULL,
    scheduled_date INTEGER NOT NULL, estimated_duration_seconds INTEGER NOT NULL,
    created_at INTEGER NOT NULL, revision INTEGER NOT NULL DEFAULT 1,
    UNIQUE(plan_id, version_number))''',
  '''CREATE TABLE workout_plan_exercises (
    id TEXT NOT NULL PRIMARY KEY,
    plan_version_id TEXT NOT NULL REFERENCES workout_plan_versions(id) ON DELETE CASCADE,
    exercise_definition_id TEXT NOT NULL REFERENCES exercise_definitions(id) ON DELETE RESTRICT,
    exercise_catalog_id TEXT NOT NULL REFERENCES exercise_catalog_entries(id) ON DELETE RESTRICT,
    position INTEGER NOT NULL, name_snapshot TEXT NOT NULL,
    target_working_sets INTEGER NOT NULL, target_reps INTEGER NOT NULL,
    target_weight_kg REAL NOT NULL, rest_seconds INTEGER NOT NULL,
    progression_increment_kg REAL NOT NULL, created_at INTEGER NOT NULL,
    revision INTEGER NOT NULL DEFAULT 1, UNIQUE(plan_version_id, position))''',
  '''CREATE TABLE workout_sessions (
    id TEXT NOT NULL PRIMARY KEY,
    plan_version_id TEXT REFERENCES workout_plan_versions(id) ON DELETE RESTRICT,
    status TEXT NOT NULL, started_at INTEGER NOT NULL, completed_at INTEGER,
    timezone_offset_minutes INTEGER NOT NULL,
    active_exercise_index INTEGER NOT NULL DEFAULT 0,
    active_set_index INTEGER NOT NULL DEFAULT 0, current_weight_kg REAL NOT NULL,
    current_reps INTEGER NOT NULL, rest_ends_at INTEGER,
    client_updated_at INTEGER NOT NULL, revision INTEGER NOT NULL DEFAULT 1)''',
  '''CREATE TABLE session_exercises (
    id TEXT NOT NULL PRIMARY KEY,
    session_id TEXT NOT NULL REFERENCES workout_sessions(id) ON DELETE CASCADE,
    plan_exercise_id TEXT REFERENCES workout_plan_exercises(id) ON DELETE RESTRICT,
    exercise_catalog_id TEXT NOT NULL REFERENCES exercise_catalog_entries(id) ON DELETE RESTRICT,
    position INTEGER NOT NULL, name_snapshot TEXT NOT NULL,
    target_working_sets INTEGER NOT NULL, target_reps INTEGER NOT NULL,
    target_weight_kg REAL NOT NULL, rest_seconds INTEGER NOT NULL,
    progression_increment_kg REAL NOT NULL, created_at INTEGER NOT NULL,
    revision INTEGER NOT NULL DEFAULT 1, UNIQUE(session_id, position))''',
  '''CREATE TABLE workout_set_logs (
    id TEXT NOT NULL PRIMARY KEY,
    session_id TEXT NOT NULL REFERENCES workout_sessions(id) ON DELETE CASCADE,
    session_exercise_id TEXT NOT NULL REFERENCES session_exercises(id) ON DELETE CASCADE,
    exercise_catalog_id TEXT NOT NULL REFERENCES exercise_catalog_entries(id) ON DELETE RESTRICT,
    set_number INTEGER NOT NULL, set_type TEXT NOT NULL,
    target_weight_kg REAL NOT NULL, target_reps INTEGER NOT NULL,
    actual_weight_kg REAL NOT NULL, actual_reps INTEGER NOT NULL, rpe REAL,
    completed_at INTEGER NOT NULL, client_updated_at INTEGER NOT NULL,
    deleted_at INTEGER, revision INTEGER NOT NULL DEFAULT 1,
    UNIQUE(session_exercise_id, set_type, set_number))''',
  '''CREATE TABLE sync_outbox_entries (
    operation_id TEXT NOT NULL PRIMARY KEY, entity_type TEXT NOT NULL,
    entity_id TEXT NOT NULL, entity_revision INTEGER NOT NULL,
    operation_kind TEXT NOT NULL, payload_json TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending', retry_count INTEGER NOT NULL DEFAULT 0,
    next_attempt_at INTEGER, last_attempt_at INTEGER, last_error TEXT,
    created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
    UNIQUE(entity_type, entity_id, entity_revision, operation_kind))''',
];

const _phase2Data = [
  '''INSERT INTO exercise_catalog_entries
    VALUES ('bench', 'Bench Press', 'chest', 'barbell', 1, 1700000000, 1700000000, 1)''',
  '''INSERT INTO workout_sessions VALUES
    ('session-a', NULL, 'active', 1700000000, NULL, 330, 0, 1, 52.5, 7,
    1700000120, 1700000030, 7)''',
  '''INSERT INTO session_exercises VALUES
    ('session-exercise-a', 'session-a', NULL, 'bench', 0, 'Original Bench Snapshot',
    3, 8, 50.0, 90, 2.5, 1700000000, 1)''',
  '''INSERT INTO workout_set_logs VALUES
    ('set-a', 'session-a', 'session-exercise-a', 'bench', 1, 'working', 50.0, 8,
    52.5, 7, 8.0, 1700000030, 1700000030, NULL, 3)''',
  '''INSERT INTO sync_outbox_entries VALUES
    ('operation-a', 'logged_set', 'set-a', 3, 'upsert', '{"id":"set-a","actual_reps":7}',
    'pending', 2, 1700000300, 1700000200, 'offline', 1700000030, 1700000200)''',
];
