enum PlanAccessStatus { none, generating, locked, unlocked }

enum EntitlementStatus { unknown, inactive, pending, active }

class AppAccessState {
  const AppAccessState({
    required this.isAuthenticated,
    required this.hasCompletedOnboarding,
    required this.planStatus,
    required this.entitlementStatus,
    this.isInitializing = false,
    this.hasError = false,
    this.isRecoveringPassword = false,
  });

  const AppAccessState.signedOut()
    : isAuthenticated = false,
      hasCompletedOnboarding = false,
      planStatus = PlanAccessStatus.none,
      entitlementStatus = EntitlementStatus.unknown,
      isInitializing = false,
      hasError = false,
      isRecoveringPassword = false;

  const AppAccessState.foundationPreview()
    : isAuthenticated = true,
      hasCompletedOnboarding = true,
      planStatus = PlanAccessStatus.unlocked,
      entitlementStatus = EntitlementStatus.active,
      isInitializing = false,
      hasError = false,
      isRecoveringPassword = false;

  final bool isAuthenticated;
  final bool hasCompletedOnboarding;
  final PlanAccessStatus planStatus;
  final EntitlementStatus entitlementStatus;
  final bool isInitializing;
  final bool hasError;
  final bool isRecoveringPassword;

  bool get canAccessPremiumApp =>
      planStatus == PlanAccessStatus.unlocked &&
      entitlementStatus == EntitlementStatus.active;
}
