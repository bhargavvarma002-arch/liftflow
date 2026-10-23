import 'package:liftflow/features/workout/domain/models/workout_plan.dart';

abstract interface class WorkoutRepository {
  Future<WorkoutPlan> getTodayWorkout();
}
