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

  // A completed profile should immediately open its real plan preview.
  // Existing users entering from a public route still go to Today.
  if (location == AppRoutePaths.onboarding) {
    return AppRoutePaths.generatingPlan;
  }

  final isGatedSetupRoute =
      isPublicRoute ||
      location == AppRoutePaths.session ||
      location == AppRoutePaths.lockedPlan;

  return isGatedSetupRoute ? AppRoutePaths.today : null;
}
