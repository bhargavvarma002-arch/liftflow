import 'package:flutter/material.dart';
import 'package:liftflow/app/liftflow_app.dart';
import 'package:liftflow/features/workout/data/mock_workout_repository.dart';

void main() {
  runApp(LiftFlowApp(repository: MockWorkoutRepository()));
}
