import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/features/workout/data/mock_workout_repository.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_repository.dart';

final workoutRepositoryProvider = Provider<WorkoutRepository>(
  (ref) => MockWorkoutRepository(),
);
