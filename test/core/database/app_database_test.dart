import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/core/database/app_database.dart';

void main() {
  test(
    'initializes the Phase 2 tables and account drafts at schema version 3',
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

      expect(version.read<int>('user_version'), 3);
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
    expect(version.read<int>('user_version'), 3);
  });
}
