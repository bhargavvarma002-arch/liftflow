import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/app/state/app_access_state.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';

class AppAccessController extends Notifier<AppAccessState> {
  @override
  AppAccessState build() {
    final config = ref.watch(appConfigProvider);
    if (config.enableFoundationPreview) {
      return const AppAccessState.foundationPreview();
    }
    final auth = ref.watch(authRepositoryProvider);
    if (!auth.isConfigured) return const AppAccessState.signedOut();
    final identity = ref.watch(authUserProvider);
    if (identity.hasError) return _initializing(error: true);
    if (identity.isLoading) return _initializing();
    if (identity.asData?.value == null) return const AppAccessState.signedOut();
    if (auth.isPasswordRecovery) {
      return const AppAccessState(
        isAuthenticated: true,
        hasCompletedOnboarding: false,
        planStatus: PlanAccessStatus.none,
        entitlementStatus: EntitlementStatus.unknown,
        isRecoveringPassword: true,
      );
    }
    final onboarding = ref.watch(onboardingControllerProvider);
    if (onboarding.hasError) return _initializing(error: true);
    if (onboarding.isLoading) return _initializing();
    return AppAccessState(
      isAuthenticated: true,
      hasCompletedOnboarding: onboarding.requireValue.record.hasCompletedBefore,
      planStatus: PlanAccessStatus.none,
      entitlementStatus: EntitlementStatus.unknown,
    );
  }

  AppAccessState _initializing({bool error = false}) => AppAccessState(
    isAuthenticated: false,
    hasCompletedOnboarding: false,
    planStatus: PlanAccessStatus.none,
    entitlementStatus: EntitlementStatus.unknown,
    isInitializing: true,
    hasError: error,
  );

  void applyVerifiedState(AppAccessState accessState) {
    state = accessState;
  }

  void clearSession() {
    state = const AppAccessState.signedOut();
  }
}

final appAccessProvider = NotifierProvider<AppAccessController, AppAccessState>(
  AppAccessController.new,
);
