import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/core/database/app_database.dart' hide WorkoutPlan;
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/features/onboarding/data/onboarding_repository.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/features/privacy/data/account_deletion.dart';
import 'package:liftflow/features/workout/data/development_workout_fixture.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';

void main() {
  test(
    'deletion purges only the captured account and blocks late saves',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final first = DriftWorkoutStore(
        database: database,
        userId: 'account-a',
        seedDevelopmentFixture: false,
      );
      final other = DriftWorkoutStore(
        database: database,
        userId: 'account-b',
        seedDevelopmentFixture: false,
      );
      final legacy = DriftWorkoutStore(
        database: database,
        seedDevelopmentFixture: false,
      );
      final fixture = buildDevelopmentWorkoutFixture(DateTime.now());
      WorkoutPlan plan(String id) => WorkoutPlan(
        id: 'version-$id',
        planId: 'plan-$id',
        version: 1,
        name: fixture.name,
        focus: fixture.focus,
        scheduledDate: fixture.scheduledDate,
        estimatedDuration: fixture.estimatedDuration,
        exercises: fixture.exercises,
      );
      final a = await first.startSession(plan('a'));
      final b = await other.startSession(plan('b'));
      final device = await legacy.startSession(plan('legacy'));
      final documents = UserDocumentStore(
        database: database,
        userId: 'account-a',
      );
      final otherDocs = UserDocumentStore(
        database: database,
        userId: 'account-b',
      );
      await documents.put('body', 'body-a', {'weight_kg': 80});
      await otherDocs.put('body', 'body-b', {'weight_kg': 90});
      final profiles = OnboardingRepository(
        database,
        SupabaseOnboardingRemote(null),
      );
      await profiles.saveLocal('account-a', OnboardingDraft(goal: 'strength'));
      await profiles.saveLocal(
        'account-b',
        OnboardingDraft(goal: 'general_fitness'),
      );
      await purgeDeletedLocalAccount(database, 'account-a');
      expect(await first.history(includeActive: true), isEmpty);
      expect(await first.listPlans(), isEmpty);
      expect(await documents.all('body'), isEmpty);
      expect(await profiles.readLocal('account-a'), isNull);
      expect(await first.pendingOperations(), isEmpty);
      expect((await other.loadSession(b.sessionId)).sessionId, b.sessionId);
      expect(
        (await legacy.loadSession(device.sessionId)).sessionId,
        device.sessionId,
      );
      expect(await otherDocs.all('body'), hasLength(1));
      expect(await profiles.readLocal('account-b'), isNotNull);
      await expectLater(
        documents.put('body', 'late', {'weight_kg': 81}),
        throwsStateError,
      );
      await expectLater(
        profiles.saveLocal('account-a', OnboardingDraft(goal: 'strength')),
        throwsStateError,
      );
      await expectLater(first.loadSession(a.sessionId), throwsStateError);
      await expectLater(first.startSession(plan('new-a')), throwsStateError);
      await purgeDeletedLocalAccount(database, 'account-a');
      expect(await other.history(includeActive: true), hasLength(1));
    },
  );
}
