import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/features/progress/presentation/progress_screen.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/data/development_workout_fixture.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';

void main() {
  testWidgets('progress uses saved sets and history deletion updates it', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final store = DriftWorkoutStore(
      database: db,
      userId: 'account-a',
      seedDevelopmentFixture: false,
    );
    final plan = buildDevelopmentWorkoutFixture(DateTime.now());
    var session = await store.startSession(plan);
    session = await store.updateDraft(state: session, weightKg: 80, reps: 8);
    session = await store.logCurrentSet(state: session);
    await store.finishSession(session);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          driftWorkoutStoreProvider.overrideWithValue(store),
          authUserProvider.overrideWith(
            (ref) => Stream.value(const AuthUser(id: 'account-a')),
          ),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: const ProgressScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('640 kg'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Personal records'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Barbell Bench Press'), findsWidgets);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upper Strength'));
    await tester.pumpAndSettle();
    expect(find.textContaining('640.0 kg volume'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Completed workouts will appear here.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.text('Complete a workout to see your progress.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
  });
}
