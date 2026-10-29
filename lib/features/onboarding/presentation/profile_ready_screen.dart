import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/state/app_access_controller.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/shared/design_system/app_state_view.dart';

/// A truthful phase boundary: saved answers never create a fake plan or grant
/// an entitlement. Later phases replace this with real server generation.
class ProfileReadyScreen extends ConsumerWidget {
  const ProfileReadyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const Expanded(
            child: EmptyState(
              title: 'YOUR PROFILE IS READY',
              message: 'Your fitness answers are saved. Personalized plan generation is not connected yet. No plan has been generated or subscription activated.',
              icon: Icons.check_circle_outline,
            ),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ref.read(authRepositoryProvider).signOut();
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not sign out. Please retry.'),
                    ),
                  );
                }
              }
            },
            child: const Text('Sign out'),
          ),
        ],
      ),
    ),
  );
}

class SessionLoadingScreen extends ConsumerWidget {
  const SessionLoadingScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(appAccessProvider);
    return Scaffold(
      body: SafeArea(
        child: access.hasError
            ? ErrorState(
                title: 'Could not restore your account',
                message:
                    'Please retry. Your saved workouts have not been changed.',
                onRetry: () {
                  ref.invalidate(authUserProvider);
                  ref.invalidate(onboardingControllerProvider);
                },
              )
            : const LoadingState(label: 'Restoring your account'),
      ),
    );
  }
}
