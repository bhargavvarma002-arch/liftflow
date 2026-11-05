import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/plans/presentation/routine_editor_screen.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/data/development_workout_fixture.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';

class _Auth extends UnconfiguredAuthRepository {
  @override
  AuthUser get currentUser => const AuthUser(id: 'account-a');
}

void main() {
  testWidgets(
    'free routine editing creates a new version and preserves workout snapshots',
    (tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final store = DriftWorkoutStore(
        database: database,
        userId: 'account-a',
        seedDevelopmentFixture: false,
      );
      final plan = buildDevelopmentWorkoutFixture(DateTime.now());
      final session = await store.startSession(plan);
      await store.finishSession(await store.logCurrentSet(state: session));
      final original = (await store.listPlans()).single;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            driftWorkoutStoreProvider.overrideWithValue(store),
            authRepositoryProvider.overrideWithValue(_Auth()),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<bool>(
                      builder: (_) =>
                          RoutineEditorScreen(plan: original, editing: true),
                    ),
                  ),
                  child: const Text('Edit routine'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Edit routine'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Routine name'),
        'My revised routine',
      );
      await tester.scrollUntilVisible(
        find.widgetWithText(TextFormField, 'Sets').first,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Sets').first,
        '4',
      );
      await tester.scrollUntilVisible(
        find.text('Save routine'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save routine'));
      await tester.pumpAndSettle();
      expect(find.text('Edit routine'), findsOneWidget);
      final saved = await store.listPlans();
      expect(saved, hasLength(2));
      final edited = saved.singleWhere((p) => p.version == 2);
      expect(edited.name, 'My revised routine');
      expect(edited.exercises.first.targetSets, 4);
      final history = (await store.history()).single;
      expect(history.plan.name, original.name);
      expect(
        history.plan.exercises.first.targetSets,
        original.exercises.first.targetSets,
      );
      expect(history.completedSets, hasLength(1));
      expect((await store.documents!.get('plan', edited.id))!.pending, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await database.close();
    },
  );
}
