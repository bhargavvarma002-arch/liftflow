import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/router/app_route_guard.dart';
import 'package:liftflow/app/router/app_route_paths.dart';
import 'package:liftflow/app/state/app_access_state.dart';

void main() {
  group('app route guard', () {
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

    test('requires generation when no saved plan exists', () {
      const access = AppAccessState(
        isAuthenticated: true,
        hasCompletedOnboarding: true,
        planStatus: PlanAccessStatus.none,
        entitlementStatus: EntitlementStatus.inactive,
      );

      expect(
        resolveAppRedirect(access, AppRoutePaths.today),
        AppRoutePaths.generatingPlan,
      );
    });

    test('keeps an unpaid generated plan behind the locked route', () {
      const access = AppAccessState(
        isAuthenticated: true,
        hasCompletedOnboarding: true,
        planStatus: PlanAccessStatus.locked,
        entitlementStatus: EntitlementStatus.inactive,
      );

      expect(
        resolveAppRedirect(access, AppRoutePaths.plan),
        AppRoutePaths.lockedPlan,
      );
      expect(resolveAppRedirect(access, AppRoutePaths.lockedPlan), isNull);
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
