import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/app/liftflow_app.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/domain/models/exercise_prescription.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_repository.dart';

import '../helpers/fake_workout_session_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final robotoLoader = FontLoader('Roboto')
      ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Bold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Black.ttf'));
    final materialIconsLoader = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    final cupertinoIconsLoader =
        FontLoader('packages/cupertino_icons/CupertinoIcons')..addFont(
          rootBundle.load('packages/cupertino_icons/assets/CupertinoIcons.ttf'),
        );
    await Future.wait([
      robotoLoader.load(),
      materialIconsLoader.load(),
      cupertinoIconsLoader.load(),
    ]);
  });

  testWidgets('captures offline logging and restart recovery states', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sessionRepository = FakeWorkoutSessionRepository(
      now: () => DateTime(2026, 10, 23, 9),
    );
    const planRepository = _GoldenPlanRepository();

    await _pumpApp(tester, planRepository, sessionRepository);
    await expectLater(
      find.byType(LiftFlowApp),
      matchesGoldenFile('baselines/phase_2/01_today_fresh.png'),
    );

    await tester.tap(find.text('Start Workout'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LiftFlowApp),
      matchesGoldenFile('baselines/phase_2/02_active_workout.png'),
    );

    await tester.tap(find.text('+2.5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete Set'));
    await tester.pump();
    expect(find.text('Rest 01:30'), findsOneWidget);
    expect(sessionRepository.activeState!.completedSets, hasLength(1));
    await expectLater(
      find.byType(LiftFlowApp),
      matchesGoldenFile('baselines/phase_2/03_first_set_persisted.png'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await _pumpApp(tester, planRepository, sessionRepository);
    expect(find.text('Resume Workout'), findsOneWidget);
    await expectLater(
      find.byType(LiftFlowApp),
      matchesGoldenFile('baselines/phase_2/04_recovery_after_restart.png'),
    );

    await tester.tap(find.text('Resume Workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete Set'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete Set'));
    await tester.pumpAndSettle();
    expect(find.text('Workout Complete'), findsOneWidget);
    await expectLater(
      find.byType(LiftFlowApp),
      matchesGoldenFile('baselines/phase_2/05_workout_complete.png'),
    );
  });
}

Future<void> _pumpApp(
  WidgetTester tester,
  WorkoutRepository planRepository,
  FakeWorkoutSessionRepository sessionRepository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environment: AppEnvironment.development,
            enableFoundationPreview: true,
          ),
        ),
        workoutRepositoryProvider.overrideWithValue(planRepository),
        workoutSessionRepositoryProvider.overrideWithValue(sessionRepository),
        workoutClockProvider.overrideWithValue(sessionRepository.now),
      ],
      child: const LiftFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _GoldenPlanRepository implements WorkoutRepository {
  const _GoldenPlanRepository();

  @override
  Future<WorkoutPlan> getTodayWorkout() async {
    return WorkoutPlan(
      id: '00000000-0000-7000-8000-000000006002',
      planId: '00000000-0000-7000-8000-000000006001',
      version: 1,
      name: 'Upper Strength',
      focus: 'Chest, back & shoulders',
      scheduledDate: DateTime(2026, 10, 23),
      estimatedDuration: const Duration(minutes: 20),
      exercises: const [
        ExercisePrescription(
          id: '00000000-0000-7000-8000-000000006101',
          prescriptionId: '00000000-0000-7000-8000-000000006201',
          name: 'Barbell Bench Press',
          targetSets: 3,
          targetReps: 8,
          targetWeightKg: 60,
          restDuration: Duration(seconds: 90),
          progressionIncrementKg: 2.5,
        ),
      ],
    );
  }
}
