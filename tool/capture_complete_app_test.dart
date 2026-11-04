import 'package:liftflow/features/sync/presentation/sync_screen.dart';
import 'package:liftflow/features/privacy/presentation/delete_account_screen.dart';
import 'package:liftflow/features/plans/presentation/routine_editor_screen.dart';
import 'package:liftflow/features/settings/application/settings_providers.dart';
import 'package:liftflow/features/settings/data/local_reminders.dart';
import 'package:liftflow/features/settings/domain/app_preferences.dart';
import 'package:liftflow/features/settings/presentation/settings_screen.dart';
import 'package:liftflow/features/body/presentation/body_metrics_screen.dart';
import 'package:liftflow/features/sharing/presentation/share_card_screen.dart';
import 'package:liftflow/features/workout/presentation/screens/workout_tools_screen.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/ai/presentation/ai_coach_screen.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/auth/presentation/account_access_screen.dart';
import 'package:liftflow/features/exercises/application/exercise_catalog_provider.dart';
import 'package:liftflow/features/exercises/data/curated_exercises.dart';
import 'package:liftflow/features/exercises/presentation/exercise_library_screen.dart';
import 'package:liftflow/features/history/presentation/history_screen.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/onboarding/data/onboarding_repository.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/features/plans/presentation/plans_screen.dart';
import 'package:liftflow/features/premium/application/premium_controller.dart';
import 'package:liftflow/features/premium/domain/premium_models.dart';
import 'package:liftflow/features/premium/presentation/membership_screen.dart';
import 'package:liftflow/features/profile/presentation/profile_screen.dart';
import 'package:liftflow/features/progress/presentation/progress_screen.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/application/workout_session_controller.dart';
import 'package:liftflow/features/workout/data/development_workout_fixture.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';
import 'package:liftflow/features/workout/domain/services/workout_summary_calculator.dart';
import 'package:liftflow/features/workout/presentation/screens/active_workout_screen.dart';
import 'package:liftflow/features/workout/presentation/screens/quick_workout_builder.dart';
import 'package:liftflow/features/workout/presentation/screens/today_workout_screen.dart';
import 'package:liftflow/features/workout/presentation/screens/workout_summary_screen.dart';

void main() {
  testWidgets('capture current Flutter screens using explicit test fixtures', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final fonts = FontLoader('Roboto')
      ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Bold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Black.ttf'));
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await Future.wait([fonts.load(), icons.load()]);
    final emptyDb = AppDatabase.forTesting(NativeDatabase.memory());
    final historyDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(emptyDb.close);
    addTearDown(historyDb.close);
    final empty = DriftWorkoutStore(
      database: emptyDb,
      userId: 'fixture-account',
      seedDevelopmentFixture: false,
    );
    final history = DriftWorkoutStore(
      database: historyDb,
      userId: 'fixture-account',
      seedDevelopmentFixture: false,
    );
    var session = await history.startSession(
      buildDevelopmentWorkoutFixture(DateTime.now()),
    );
    session = await history.logCurrentSet(state: session);
    final completed = await history.finishSession(session);
    Future<void> capture(
      String name,
      Widget screen,
      AppDatabase db,
      DriftWorkoutStore store, {
      bool configured = true,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            reminderGatewayProvider.overrideWithValue(_Reminders()),
            driftWorkoutStoreProvider.overrideWithValue(store),
            authRepositoryProvider.overrideWithValue(
              configured ? _Auth() : const UnconfiguredAuthRepository(),
            ),
            authUserProvider.overrideWith(
              (ref) => Stream.value(
                configured ? const AuthUser(id: 'fixture-account') : null,
              ),
            ),
            onboardingControllerProvider.overrideWith(_Profile.new),
            exerciseCatalogProvider.overrideWith(
              (ref) => Stream.value(curatedExercises),
            ),
            premiumControllerProvider.overrideWith(_Premium.new),
            premiumAccessProvider.overrideWithValue(false),
          ],
          child: RepaintBoundary(
            key: const Key('capture'),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.dark,
              home: screen,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('capture')),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('docs/screenshots/complete_app/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
    }

    await capture(
      '01_google_setup_required',
      const AccountAccessScreen(),
      emptyDb,
      empty,
      configured: false,
    );
    await capture(
      '02_quick_workout_empty_fixture',
      TodayWorkoutScreen(
        repository: empty,
        sessionRepository: empty,
        allowQuickWorkout: true,
      ),
      emptyDb,
      empty,
    );
    await capture(
      '03_exercise_picker_fixture',
      const QuickWorkoutBuilder(),
      emptyDb,
      empty,
    );
    await capture(
      '04_exercise_library_fixture',
      const ExerciseLibraryScreen(),
      emptyDb,
      empty,
    );
    await capture(
      '05_plan_preview_fixture',
      const PlansScreen(),
      emptyDb,
      empty,
    );
    await capture(
      '06_progress_fixture',
      const ProgressScreen(),
      historyDb,
      history,
    );
    await capture(
      '07_history_fixture',
      const HistoryScreen(),
      historyDb,
      history,
    );
    await capture('08_profile_fixture', const ProfileScreen(), emptyDb, empty);
    await capture(
      '09_membership_unconfigured_fixture',
      const MembershipScreen(),
      emptyDb,
      empty,
    );
    await capture(
      '10_ai_unavailable_fixture',
      const AiCoachScreen(),
      emptyDb,
      empty,
    );
    final active = await empty.startSession(
      buildDevelopmentWorkoutFixture(DateTime.now()),
    );
    final controller = WorkoutSessionController(
      initialState: active,
      repository: empty,
      enableHaptics: false,
    );
    await capture(
      '11_active_workout_fixture',
      ActiveWorkoutScreen(controller: controller, allowEditing: true),
      emptyDb,
      empty,
    );
    await capture(
      '13_workout_tools_fixture',
      WorkoutToolsScreen(controller: controller, store: empty),
      emptyDb,
      empty,
    );
    controller.dispose();
    await capture(
      '14_settings_fixture',
      const SettingsScreen(),
      emptyDb,
      empty,
    );
    await capture(
      '15_body_weight_empty_fixture',
      const BodyMetricsScreen(),
      emptyDb,
      empty,
    );
    await capture(
      '16_share_card_fixture',
      const ShareCardScreen(
        title: 'Workout complete',
        metrics: {'sets': '12', 'volume': '640 kg'},
      ),
      emptyDb,
      empty,
    );
    await capture(
      '17_sync_unconfigured_fixture',
      const SyncScreen(),
      emptyDb,
      empty,
    );
    await capture(
      '18_delete_account_fixture',
      const DeleteAccountScreen(),
      emptyDb,
      empty,
    );
    await capture(
      '19_routine_editor_fixture',
      RoutineEditorScreen(plan: buildDevelopmentWorkoutFixture(DateTime.now())),
      emptyDb,
      empty,
    );
    await capture(
      '12_workout_summary_fixture',
      WorkoutSummaryScreen(
        summary: const WorkoutSummaryCalculator().calculate(completed),
      ),
      historyDb,
      history,
    );
  });
}

class _Auth extends UnconfiguredAuthRepository {
  @override
  AuthUser? get currentUser => const AuthUser(id: 'fixture-account');
  @override
  bool get isConfigured => true;
}

class _Profile extends OnboardingController {
  @override
  Future<OnboardingState> build() async => OnboardingState(
    record: OnboardingRecord(
      draft: OnboardingDraft(
        goal: 'strength',
        experience: 'beginner',
        age: 30,
        heightCm: 175,
        weightKg: 75,
        equipment: 'full_gym',
        trainingDays: 3,
        sessionMinutes: 45,
        consent: true,
      ),
      completedAt: DateTime.utc(2026, 10, 29),
    ),
  );
}

class _Premium extends PremiumController {
  @override
  Future<PremiumState> build() async =>
      const PremiumState(userId: 'fixture-account', storeAvailable: false);
}

class _Reminders implements ReminderGateway {
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<void> apply(AppPreferences preferences) async {}
}
