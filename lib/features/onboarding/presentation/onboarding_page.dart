import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/onboarding/presentation/onboarding_screen.dart';
import 'package:liftflow/features/exercises/data/curated_exercises.dart';
import 'package:liftflow/shared/design_system/app_state_view.dart';

class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key, this.editing = false});
  final bool editing;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final userId = ref.watch(authUserProvider).asData?.value?.id;
    if (userId == null) {
      return const Scaffold(body: LoadingState(label: 'Loading your account'));
    }
    final controller = ref.read(onboardingControllerProvider.notifier);
    final current = ref.watch(onboardingControllerProvider);
    return current.when(
      skipLoadingOnReload: false,
      skipLoadingOnRefresh: false,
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
        key: ValueKey('onboarding:$userId'),
        draft: value.record.draft,
        editing: editing,
        exerciseOptions: {
          for (final exercise in curatedExercises) exercise.id: exercise.name,
        },
        onClose: editing
            ? () async {
                if (context.mounted) Navigator.of(context).maybePop();
              }
            : null,
        saving: value.saving,
        syncing: value.syncing,
        error: value.error,
        remoteConfigured: ref.watch(onboardingRemoteProvider).isConfigured,
        legalConfigured: config.hasInAppLegalDocuments,
        privacyText: config.privacyText,
        termsText: config.termsText,
        onChanged: (draft) async {
          if (ref.read(authRepositoryProvider).currentUser?.id == userId) {
            await controller.save(draft);
          }
        },
        onComplete: (draft) async {
          if (ref.read(authRepositoryProvider).currentUser?.id != userId) {
            return;
          }
          await controller.complete(draft);
          if (editing &&
              context.mounted &&
              ref
                      .read(onboardingControllerProvider)
                      .asData
                      ?.value
                      .record
                      .complete ==
                  true) {
            Navigator.of(context).maybePop();
          }
        },
        onSignOut: () async {
          if (ref.read(authRepositoryProvider).currentUser?.id != userId) {
            return;
          }
          final pending =
              ref
                  .read(onboardingControllerProvider)
                  .asData
                  ?.value
                  .record
                  .pending ??
              false;
          if (pending) {
            final leave = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Unsynced profile changes'),
                content: const Text(
                  'Your latest answers are saved on this device. Sign back in with this same account to synchronize them.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Stay signed in'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            );
            if (leave != true) return;
          }
          if (ref.read(authRepositoryProvider).currentUser?.id == userId) {
            await ref.read(authRepositoryProvider).signOut();
          }
        },
        onRetrySync: () async {
          if (ref.read(authRepositoryProvider).currentUser?.id != userId) {
            return;
          }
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
          if (keep != null &&
              ref.read(authRepositoryProvider).currentUser?.id == userId) {
            await controller.retry(keepLocal: keep);
          }
        },
      ),
    );
  }
}
