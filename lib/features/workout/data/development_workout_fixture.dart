import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';

const developmentPlanId = '00000000-0000-7000-8000-000000000001';
const developmentPlanVersionId = '00000000-0000-7000-8000-000000000002';

WorkoutPlan buildDevelopmentWorkoutFixture(DateTime scheduledDate) {
  return WorkoutPlan(
    id: developmentPlanVersionId,
    planId: developmentPlanId,
    version: 1,
    name: 'Upper Strength',
    focus: 'Chest, back & shoulders',
    scheduledDate: scheduledDate,
    estimatedDuration: const Duration(minutes: 45),
    exercises: const [
      ExercisePrescription(
        id: '00000000-0000-7000-8000-000000000101',
        prescriptionId: '00000000-0000-7000-8000-000000000201',
        name: 'Barbell Bench Press',
        targetSets: 3,
        targetReps: 8,
        targetWeightKg: 60,
        restDuration: Duration(seconds: 90),
        progressionIncrementKg: 2.5,
      ),
      ExercisePrescription(
        id: '00000000-0000-7000-8000-000000000102',
        prescriptionId: '00000000-0000-7000-8000-000000000202',
        name: 'Barbell Row',
        targetSets: 3,
        targetReps: 10,
        targetWeightKg: 50,
        restDuration: Duration(seconds: 75),
        progressionIncrementKg: 2.5,
      ),
      ExercisePrescription(
        id: '00000000-0000-7000-8000-000000000103',
        prescriptionId: '00000000-0000-7000-8000-000000000203',
        name: 'Shoulder Press',
        targetSets: 3,
        targetReps: 8,
        targetWeightKg: 30,
        restDuration: Duration(seconds: 75),
        progressionIncrementKg: 2.5,
      ),
      ExercisePrescription(
        id: '00000000-0000-7000-8000-000000000104',
        prescriptionId: '00000000-0000-7000-8000-000000000204',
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
