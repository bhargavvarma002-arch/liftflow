import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_repository.dart';
import 'package:liftflow/features/workout/presentation/screens/today_workout_screen.dart';

class LiftFlowApp extends StatelessWidget {
  const LiftFlowApp({super.key, required this.repository});

  final WorkoutRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LiftFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: TodayWorkoutScreen(repository: repository),
    );
  }
}
