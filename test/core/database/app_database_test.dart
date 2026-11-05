import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/core/database/app_database.dart';

void main() {
  test(
    'initializes the Phase 2 tables and account drafts at schema version 5',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);

      final tables = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
          )
          .get();
      final names = tables.map((row) => row.read<String>('name')).toSet();
      final version = await database
          .customSelect('PRAGMA user_version')
          .getSingle();

      expect(version.read<int>('user_version'), 5);
      expect(
        names,
        containsAll(<String>{
          'exercise_catalog_entries',
          'exercise_definitions',
          'workout_plans',
          'workout_plan_versions',
          'workout_plan_exercises',
          'workout_sessions',
          'session_exercises',
          'workout_set_logs',
          'sync_outbox_entries',
          'local_onboarding_drafts',
        }),
      );
    },
  );

  test('migrates a version 1 database by creating the sync outbox', () async {
    final tempDirectory = await Directory.systemTemp.createTemp(
      'liftflow-migration-',
    );
    addTearDown(() => tempDirectory.delete(recursive: true));
    final file = File(
      '${tempDirectory.path}${Platform.pathSeparator}test.sqlite',
    );

    final initial = AppDatabase.forTesting(NativeDatabase(file));
    await initial.customSelect('SELECT 1').getSingle();
    await initial.customStatement('DROP TABLE sync_outbox_entries');
    await initial.customStatement('DROP TABLE local_onboarding_drafts');
    await initial.customStatement('PRAGMA user_version = 1');
    await initial.close();

    final migrated = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(migrated.close);
    final outboxTable = await migrated
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'sync_outbox_entries'",
        )
        .getSingleOrNull();
    final version = await migrated
        .customSelect('PRAGMA user_version')
        .getSingle();

    expect(outboxTable?.read<String>('name'), 'sync_outbox_entries');
    expect(version.read<int>('user_version'), 5);
  });
  test('version 4 upgrade retains queued operations and adds durable sync metadata', () async {
    final directory = await Directory.systemTemp.createTemp('liftflow-v4-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/v4.sqlite');
    final previous = AppDatabase.forTesting(NativeDatabase(file));
    await previous.customStatement(
      "INSERT INTO sync_outbox_entries(operation_id,user_id,entity_type,entity_id,entity_revision,operation_kind,payload_json,created_at,updated_at) VALUES('operation','account-a','settings','settings-id',1,'upsert','{}',1,1)",
    );
    await previous.customStatement('DROP TABLE local_sync_states');
    await previous.customStatement(
      'ALTER TABLE sync_outbox_entries DROP COLUMN base_remote_revision',
    );
    await previous.customStatement('PRAGMA user_version = 4');
    await previous.close();
    final upgraded = AppDatabase.forTesting(NativeDatabase(file));
    try {
      final operations = await upgraded
          .select(upgraded.syncOutboxEntries)
          .get();
      expect(operations.single.operationId, 'operation');
      expect(operations.single.userId, 'account-a');
      expect(operations.single.payloadJson, '{}');
      expect(operations.single.baseRemoteRevision, isNull);
      expect(await upgraded.select(upgraded.localSyncStates).get(), isEmpty);
    } finally {
      await upgraded.close();
    }
  });
}
