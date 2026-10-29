import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/onboarding/presentation/onboarding_screen.dart';
import 'package:liftflow/shared/design_system/app_state_view.dart';

class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final current = ref.watch(onboardingControllerProvider);
    return current.when(
      loading: () =>
          const Scaffold(body: LoadingState(label: 'Loading your answers')),
      error: (_, _) => Scaffold(
        body: ErrorState(
          title: 'Could not open your profile',
          message: 'Your workouts have not been changed.',
          onRetry: () => ref.invalidate(onboardingControllerProvider),
        ),
      ),
      data: (value) => OnboardingScreen(
        draft: value.record.draft,
        saving: value.saving,
        syncing: value.syncing,
        error: value.error,
        remoteConfigured: ref.watch(onboardingRemoteProvider).isConfigured,
        legalConfigured: config.hasLegalConfiguration,
        privacyUrl: config.privacyUrl,
        termsUrl: config.termsUrl,
        onChanged: controller.save,
        onComplete: controller.complete,
        onSignOut: () => ref.read(authRepositoryProvider).signOut(),
        onRetrySync: () async {
          if (!value.conflict) {
            await controller.retry();
            return;
          }
          final keep = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Choose your saved answers'),
              content: const Text(
                'Another device changed your cloud draft. Keep this device’s answers, or replace them with the cloud answers? Your workouts are not affected.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Use cloud answers'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Keep this device'),
                ),
              ],
            ),
          );
          if (keep != null) await controller.retry(keepLocal: keep);
        },
      ),
    );
  }
}
