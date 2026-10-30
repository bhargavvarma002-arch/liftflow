import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/features/workout/data/development_workout_fixture.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';

void main() {
  test('account workouts and pending operations remain isolated', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final a = DriftWorkoutStore(
      database: db,
      userId: 'account-a',
      seedDevelopmentFixture: false,
    );
    final b = DriftWorkoutStore(
      database: db,
      userId: 'account-b',
      seedDevelopmentFixture: false,
    );
    final legacy = DriftWorkoutStore(
      database: db,
      seedDevelopmentFixture: false,
    );
    final plan = buildDevelopmentWorkoutFixture(DateTime(2026, 10, 23));
    await a.savePlan(plan);
    final session = await a.startSession(plan);
    await a.logCurrentSet(state: session);
    expect(await a.recoverActiveSession(), isNotNull);
    expect(await b.recoverActiveSession(), isNull);
    expect(await legacy.recoverActiveSession(), isNull);
    expect(await b.listPlans(), isEmpty);
    expect(await b.pendingOperations(), isEmpty);
    await expectLater(b.loadSession(session.sessionId), throwsStateError);
    await expectLater(b.savePlan(plan), throwsStateError);
  });
}
