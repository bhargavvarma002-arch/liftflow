import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';

final workoutHistoryProvider = StreamProvider<List<WorkoutSessionState>>(
  (ref) => ref.watch(driftWorkoutStoreProvider).watchHistory(),
);
