enum PlanAccessStatus { none, generating, locked, unlocked }

enum EntitlementStatus { unknown, inactive, pending, active }

class AppAccessState {
  const AppAccessState({
    required this.isAuthenticated,
    required this.hasCompletedOnboarding,
    required this.planStatus,
    required this.entitlementStatus,
  });

  const AppAccessState.signedOut()
    : isAuthenticated = false,
      hasCompletedOnboarding = false,
      planStatus = PlanAccessStatus.none,
      entitlementStatus = EntitlementStatus.unknown;

  const AppAccessState.foundationPreview()
    : isAuthenticated = true,
      hasCompletedOnboarding = true,
      planStatus = PlanAccessStatus.unlocked,
      entitlementStatus = EntitlementStatus.active;

  final bool isAuthenticated;
  final bool hasCompletedOnboarding;
  final PlanAccessStatus planStatus;
  final EntitlementStatus entitlementStatus;

  bool get canAccessPremiumApp =>
      planStatus == PlanAccessStatus.unlocked &&
      entitlementStatus == EntitlementStatus.active;
}
