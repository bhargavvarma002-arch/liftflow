import 'package:liftflow/app/router/app_route_paths.dart';
import 'package:liftflow/app/state/app_access_state.dart';

String? resolveAppRedirect(AppAccessState access, String location) {
  if (access.isInitializing) {
    return location == AppRoutePaths.session ? null : AppRoutePaths.session;
  }
  if (access.isRecoveringPassword) {
    return location == AppRoutePaths.accountAccess
        ? null
        : AppRoutePaths.accountAccess;
  }
  final isPublicRoute =
      location == AppRoutePaths.welcome ||
      location == AppRoutePaths.accountAccess;

  if (!access.isAuthenticated) {
    return isPublicRoute ? null : AppRoutePaths.welcome;
  }

  if (!access.hasCompletedOnboarding) {
    return location == AppRoutePaths.onboarding
        ? null
        : AppRoutePaths.onboarding;
  }

  if (access.planStatus == PlanAccessStatus.none ||
      access.planStatus == PlanAccessStatus.generating) {
    return location == AppRoutePaths.generatingPlan
        ? null
        : AppRoutePaths.generatingPlan;
  }

  if (!access.canAccessPremiumApp) {
    return location == AppRoutePaths.lockedPlan
        ? null
        : AppRoutePaths.lockedPlan;
  }

  final isGatedSetupRoute =
      isPublicRoute ||
      location == AppRoutePaths.onboarding ||
      location == AppRoutePaths.generatingPlan ||
      location == AppRoutePaths.lockedPlan;

  return isGatedSetupRoute ? AppRoutePaths.today : null;
}
