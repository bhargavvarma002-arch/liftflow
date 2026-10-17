import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_repository.dart';

class MockWorkoutRepository implements WorkoutRepository {
  @override
  WorkoutPlan getTodayWorkout() {
    return WorkoutPlan(
      id: 'upper-strength-a',
      name: 'Upper Strength',
      focus: 'Chest, back & shoulders',
      scheduledDate: DateTime.now(),
      estimatedDuration: const Duration(minutes: 45),
      exercises: const [
        ExercisePrescription(
          id: 'bench-press',
          name: 'Barbell Bench Press',
          targetSets: 3,
          targetReps: 8,
          targetWeightKg: 60,
          restDuration: Duration(seconds: 90),
          progressionIncrementKg: 2.5,
        ),
        ExercisePrescription(
          id: 'barbell-row',
          name: 'Barbell Row',
          targetSets: 3,
          targetReps: 10,
          targetWeightKg: 50,
          restDuration: Duration(seconds: 75),
          progressionIncrementKg: 2.5,
        ),
        ExercisePrescription(
          id: 'shoulder-press',
          name: 'Shoulder Press',
          targetSets: 3,
          targetReps: 8,
          targetWeightKg: 30,
          restDuration: Duration(seconds: 75),
          progressionIncrementKg: 2.5,
        ),
        ExercisePrescription(
          id: 'lat-pulldown',
          name: 'Lat Pulldown',
          targetSets: 3,
          targetReps: 10,
          targetWeightKg: 45,
          restDuration: Duration(seconds: 60),
          progressionIncrementKg: 2.5,
        ),
      ],
    );
  }
}
