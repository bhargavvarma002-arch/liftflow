import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/sync/application/sync_controller.dart';
import 'package:liftflow/features/settings/application/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liftflow/app/router/app_route_guard.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/app/router/app_route_paths.dart';
import 'package:liftflow/app/router/router_refresh_notifier.dart';
import 'package:liftflow/app/shell/liftflow_shell.dart';
import 'package:liftflow/app/state/app_access_controller.dart';
import 'package:liftflow/features/foundation/presentation/foundation_destination_screen.dart';
import 'package:liftflow/features/progress/presentation/progress_screen.dart';
import 'package:liftflow/features/profile/presentation/profile_screen.dart';
import 'package:liftflow/features/welcome/presentation/welcome_screen.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/presentation/screens/today_workout_screen.dart';
import 'package:liftflow/features/auth/presentation/account_access_screen.dart';
import 'package:liftflow/features/onboarding/presentation/onboarding_page.dart';
import 'package:liftflow/features/plans/presentation/plans_screen.dart';
import 'package:liftflow/features/onboarding/presentation/profile_ready_screen.dart';

final routerRefreshProvider = Provider<RouterRefreshNotifier>((ref) {
  final notifier = RouterRefreshNotifier();
  ref.listen(appAccessProvider, (_, _) => notifier.refresh());
  ref.onDispose(notifier.dispose);
  return notifier;
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ref.watch(routerRefreshProvider);

  return GoRouter(
    initialLocation: AppRoutePaths.welcome,
    refreshListenable: refreshNotifier,
    redirect: (context, state) =>
        resolveAppRedirect(ref.read(appAccessProvider), state.uri.path),
    errorBuilder: (context, state) => FoundationDestinationScreen(
      title: 'WE LOST THAT ROUTE',
      message: state.error?.toString() ?? 'This screen is not available.',
      showBackButton: true,
    ),
    routes: [
      GoRoute(
        path: AppRoutePaths.session,
        builder: (context, state) => const SessionLoadingScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.accountAccess,
        builder: (context, state) => AccountAccessScreen(
          createAccount: state.uri.queryParameters['mode'] == 'create',
        ),
      ),
      GoRoute(
        path: AppRoutePaths.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutePaths.generatingPlan,
        builder: (context, state) => const PlansScreen(afterOnboarding: true),
      ),
      GoRoute(
        path: AppRoutePaths.lockedPlan,
        builder: (context, state) => const FoundationDestinationScreen(
          title: 'YOUR PLAN IS LOCKED',
          message: 'The secure personalized preview and verified subscription unlock are implemented in their approved phases.',
        ),
      ),
      GoRoute(
        path: AppRoutePaths.plan,
        builder: (context, state) => const FoundationDestinationScreen(
          title: 'YOUR TRAINING PLAN',
          message: 'Full plan details are shown here only after verified entitlement.',
        ),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            LiftFlowShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppRoutePaths.today,
            builder: (context, state) => Consumer(
              builder: (context, ref, _) => TodayWorkoutScreen(
                repository: ref.watch(workoutRepositoryProvider),
                sessionRepository: ref.watch(workoutSessionRepositoryProvider),
                clock: ref.watch(workoutClockProvider),
                imperial:
                    ref
                        .watch(onboardingControllerProvider)
                        .asData
                        ?.value
                        .record
                        .draft
                        .units ==
                    'imperial',
                plansEpoch:
                    ref
                        .watch(savedWorkoutPlansProvider)
                        .asData
                        ?.value
                        .map((p) => p.id)
                        .join(',')
                        .hashCode ??
                    0,
                syncEpoch:
                    ref.watch(syncControllerProvider).asData?.value.epoch ?? 0,
                enableHaptics:
                    ref.watch(appPreferencesProvider).asData?.value.haptics ??
                    true,
                accountId: ref.watch(authUserProvider).asData?.value?.id,
                allowQuickWorkout: !ref
                    .watch(appConfigProvider)
                    .enableFoundationPreview,
              ),
            ),
          ),
          GoRoute(
            path: AppRoutePaths.progress,
            builder: (context, state) => const ProgressScreen(),
          ),
          GoRoute(
            path: AppRoutePaths.you,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});
