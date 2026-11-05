import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/features/workout/application/workout_session_controller.dart';
import 'package:liftflow/features/workout/data/development_workout_fixture.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';
import 'package:liftflow/features/workout/presentation/screens/active_workout_screen.dart';

void main() {
  Finder toolsScroll() => find
      .descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      )
      .first;
  testWidgets(
    'workout tools pause, reorder, edit saved set and finish actual work',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final store = DriftWorkoutStore(
        database: db,
        seedDevelopmentFixture: false,
      );
      var session = await store.startSession(
        buildDevelopmentWorkoutFixture(DateTime.now()),
      );
      session = await store.logCurrentSet(state: session, rpe: 9, rir: 1);
      final controller = WorkoutSessionController(
        initialState: session,
        repository: store,
        enableHaptics: false,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: ActiveWorkoutScreen(controller: controller, allowEditing: true),
        ),
      );
      await tester.tap(find.byTooltip('Manage workout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pause workout'));
      await tester.pumpAndSettle();
      expect(controller.state.isPaused, isTrue);
      await tester.tap(find.text('Resume workout'));
      await tester.pumpAndSettle();
      expect(controller.state.isPaused, isFalse);
      final first = controller.state.plan.exercises.first.name;
      await tester.scrollUntilVisible(
        find.byTooltip('Move exercise 1 down'),
        200,
        scrollable: toolsScroll(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Move exercise 1 down'));
      await tester.pumpAndSettle();
      expect(controller.state.plan.exercises[1].name, first);
      final saved = find.textContaining('kg ×');
      await tester.scrollUntilVisible(saved, 200, scrollable: toolsScroll());
      await tester.pumpAndSettle();
      await tester.tap(saved);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Repetitions'),
        '11',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'RPE (optional, 1–10)'),
        '',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Reps in reserve (optional, 0–10)'),
        '',
      );
      await tester.tap(find.text('Save set'));
      await tester.pumpAndSettle();
      expect(controller.state.completedSets.single.reps, 11);
      expect(controller.state.completedSets.single.rpe, isNull);
      expect(controller.state.completedSets.single.rir, isNull);
      await tester.scrollUntilVisible(
        find.text('Finish workout early'),
        200,
        scrollable: toolsScroll(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish workout early'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(find.text('Workout Complete'), findsOneWidget);
      final recovered = await store.loadSession(session.sessionId);
      expect(recovered.isCompleted, isTrue);
      expect(recovered.completedSets, hasLength(1));
      expect(recovered.completedSets.single.reps, 11);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
      await db.close();
    },
  );

  testWidgets('abandon keeps saved sets and stops the active workout', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final store = DriftWorkoutStore(
      database: db,
      seedDevelopmentFixture: false,
    );
    var state = await store.startSession(
      buildDevelopmentWorkoutFixture(DateTime.now()),
    );
    state = await store.logCurrentSet(state: state);
    final controller = WorkoutSessionController(
      initialState: state,
      repository: store,
      enableHaptics: false,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ActiveWorkoutScreen(
                    controller: controller,
                    allowEditing: true,
                  ),
                ),
              ),
              child: const Text('Open workout'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Manage workout'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Abandon workout'),
      200,
      scrollable: toolsScroll(),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abandon workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abandon'));
    await tester.pumpAndSettle();
    expect(find.text('Open workout'), findsOneWidget);
    expect(await store.recoverActiveSession(), isNull);
    expect((await store.history()).single.completedSets, hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    await db.close();
  });
  testWidgets(
    'pound logging increments displayed pounds while storing canonical kilograms',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final store = DriftWorkoutStore(
        database: db,
        seedDevelopmentFixture: false,
      );
      final initial = await store.startSession(
        buildDevelopmentWorkoutFixture(DateTime.now()),
      );
      final controller = WorkoutSessionController(
        initialState: initial,
        repository: store,
        enableHaptics: false,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: ActiveWorkoutScreen(controller: controller, imperial: true),
        ),
      );
      expect(find.text('132.3 lb'), findsWidgets);
      await tester.tap(find.text('+2.5'));
      await tester.pumpAndSettle();
      expect(
        controller.state.currentWeightKg,
        closeTo(60 + 2.5 / 2.20462262185, 0.0000001),
      );
      await tester.tap(find.text('Complete Set'));
      await tester.pumpAndSettle();
      expect(
        (await store.loadSession(initial.sessionId))
            .completedSets
            .single
            .weightKg,
        closeTo(60 + 2.5 / 2.20462262185, 0.0000001),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
      await db.close();
    },
  );
}
