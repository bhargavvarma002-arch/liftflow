import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';
import 'package:liftflow/features/workout/presentation/screens/today_workout_screen.dart';

void main() {
  testWidgets('free user chooses exercises, logs a set and recovers it', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final store = DriftWorkoutStore(
      database: db,
      userId: 'account-a',
      seedDevelopmentFixture: false,
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark,
          home: TodayWorkoutScreen(
            repository: store,
            sessionRepository: store,
            allowQuickWorkout: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Create a quick workout'), findsOneWidget);
    await tester.tap(find.text('Create a quick workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Barbell Bench Press'));
    await tester.tap(find.text('Dumbbell Bench Press'));
    await tester.pump();
    await tester.tap(find.text('Start workout (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Complete Set'), findsOneWidget);
    await tester.tap(find.text('Complete Set'));
    await tester.pump(const Duration(milliseconds: 500));
    final recovered = await store.recoverActiveSession();
    expect(recovered, isNotNull);
    expect(recovered!.plan.exercises, hasLength(2));
    expect(recovered.completedSets, hasLength(1));
  });
}
