import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/router/app_route_guard.dart';
import 'package:liftflow/app/router/app_route_paths.dart';
import 'package:liftflow/app/state/app_access_state.dart';

void main() {
  group('app route guard', () {
    test(
      'restoration cannot flash a private screen before identity is known',
      () {
        const access = AppAccessState(
          isAuthenticated: false,
          hasCompletedOnboarding: false,
          planStatus: PlanAccessStatus.none,
          entitlementStatus: EntitlementStatus.unknown,
          isInitializing: true,
        );
        expect(
          resolveAppRedirect(access, AppRoutePaths.today),
          AppRoutePaths.session,
        );
        expect(resolveAppRedirect(access, AppRoutePaths.session), isNull);
      },
    );
    test(
      'password recovery remains reachable before normal onboarding guards',
      () {
        const access = AppAccessState(
          isAuthenticated: true,
          hasCompletedOnboarding: true,
          planStatus: PlanAccessStatus.none,
          entitlementStatus: EntitlementStatus.unknown,
          isRecoveringPassword: true,
        );
        expect(
          resolveAppRedirect(access, AppRoutePaths.today),
          AppRoutePaths.accountAccess,
        );
        expect(resolveAppRedirect(access, AppRoutePaths.accountAccess), isNull);
      },
    );
    test('keeps signed-out users in the public entry flow', () {
      const access = AppAccessState.signedOut();

      expect(resolveAppRedirect(access, AppRoutePaths.welcome), isNull);
      expect(resolveAppRedirect(access, AppRoutePaths.accountAccess), isNull);
      expect(
        resolveAppRedirect(access, AppRoutePaths.today),
        AppRoutePaths.welcome,
      );
    });

    test('requires onboarding before plan routes', () {
      const access = AppAccessState(
        isAuthenticated: true,
        hasCompletedOnboarding: false,
        planStatus: PlanAccessStatus.none,
        entitlementStatus: EntitlementStatus.inactive,
      );

      expect(
        resolveAppRedirect(access, AppRoutePaths.today),
        AppRoutePaths.onboarding,
      );
      expect(resolveAppRedirect(access, AppRoutePaths.onboarding), isNull);
    });

    test('allows free workout access when no saved plan exists', () {
      const access = AppAccessState(
        isAuthenticated: true,
        hasCompletedOnboarding: true,
        planStatus: PlanAccessStatus.none,
        entitlementStatus: EntitlementStatus.inactive,
      );

      expect(resolveAppRedirect(access, AppRoutePaths.today), null);
    });

    test('opens the plan preview after profile completion', () {
      const access = AppAccessState(
        isAuthenticated: true,
        hasCompletedOnboarding: true,
        planStatus: PlanAccessStatus.none,
        entitlementStatus: EntitlementStatus.inactive,
      );
      expect(
        resolveAppRedirect(access, AppRoutePaths.onboarding),
        AppRoutePaths.generatingPlan,
      );
      expect(resolveAppRedirect(access, AppRoutePaths.generatingPlan), isNull);
      expect(resolveAppRedirect(access, AppRoutePaths.today), isNull);
    });

    test('manual plans remain available without premium', () {
      const access = AppAccessState(
        isAuthenticated: true,
        hasCompletedOnboarding: true,
        planStatus: PlanAccessStatus.locked,
        entitlementStatus: EntitlementStatus.inactive,
      );

      expect(resolveAppRedirect(access, AppRoutePaths.plan), null);
      expect(
        resolveAppRedirect(access, AppRoutePaths.lockedPlan),
        AppRoutePaths.today,
      );
    });

    test('allows entitled users into the application shell', () {
      const access = AppAccessState.foundationPreview();

      expect(resolveAppRedirect(access, AppRoutePaths.today), isNull);
      expect(resolveAppRedirect(access, AppRoutePaths.progress), isNull);
      expect(
        resolveAppRedirect(access, AppRoutePaths.welcome),
        AppRoutePaths.today,
      );
    });
  });
}
