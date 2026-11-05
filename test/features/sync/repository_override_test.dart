import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/sync/application/sync_controller.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/data/development_workout_fixture.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';

void main() {
  testWidgets(
    'saved-plan and unconfigured sync providers respect an injected repository',
    (tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final store = DriftWorkoutStore(
        database: database,
        seedDevelopmentFixture: false,
      );
      await store.savePlan(buildDevelopmentWorkoutFixture(DateTime.now()));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            workoutRepositoryProvider.overrideWithValue(store),
            appDatabaseProvider.overrideWith(
              (ref) => throw StateError(
                'Must not open a platform database when a repository was injected.',
              ),
            ),
          ],
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                final plans = ref.watch(savedWorkoutPlansProvider);
                final sync = ref.watch(syncControllerProvider);
                return Column(
                  children: [
                    Text(
                      plans.hasError
                          ? 'Unexpected database access'
                          : '${plans.asData?.value.length ?? 0} saved',
                    ),
                    Text(
                      sync.hasError
                          ? 'Unexpected sync database access'
                          : 'Configured: ${sync.asData?.value.configured}',
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 saved'), findsOneWidget);
      expect(find.text('Configured: false'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await database.close();
    },
  );
}
