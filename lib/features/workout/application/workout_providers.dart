import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';
import 'package:liftflow/features/workout/domain/repositories/sync_outbox_repository.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_repository.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_session_repository.dart';

final workoutClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final driftWorkoutStoreProvider = Provider<DriftWorkoutStore>((ref) {
  final config = ref.watch(appConfigProvider);
  final userId = ref.watch(
    authUserProvider.select((identity) => identity.asData?.value?.id),
  );
  return DriftWorkoutStore(
    database: ref.watch(appDatabaseProvider),
    seedDevelopmentFixture: config.enableFoundationPreview,
    clock: ref.watch(workoutClockProvider),
    userId: config.enableFoundationPreview ? null : userId,
  );
});

final workoutRepositoryProvider = Provider<WorkoutRepository>(
  (ref) => ref.watch(driftWorkoutStoreProvider),
);

final workoutSessionRepositoryProvider = Provider<WorkoutSessionRepository>(
  (ref) => ref.watch(driftWorkoutStoreProvider),
);

final syncOutboxRepositoryProvider = Provider<SyncOutboxRepository>(
  (ref) => ref.watch(driftWorkoutStoreProvider),
);

final savedWorkoutPlansProvider = StreamProvider<List<WorkoutPlan>>((ref) {
  final repository = ref.watch(workoutRepositoryProvider);
  return repository is DriftWorkoutStore
      ? repository.watchPlans()
      : Stream.value(const <WorkoutPlan>[]);
});
