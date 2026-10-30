import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/exercises/presentation/exercise_library_screen.dart';
import 'package:liftflow/features/export/presentation/export_screen.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/onboarding/presentation/onboarding_page.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool busy = false;
  Future<void> _signOut() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final pendingProfile =
          ref.read(onboardingControllerProvider).asData?.value.record.pending ??
          false;
      final pendingWorkouts = await ref
          .read(driftWorkoutStoreProvider)
          .pendingOperations(limit: 1);
      if (!mounted) return;
      final pending = pendingProfile || pendingWorkouts.isNotEmpty;
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sign out?'),
          content: Text(
            pending
                ? 'Some changes are not synced. They remain on this device and can only be accessed by this account. Sign in again with the same account to sync them.'
                : 'You can sign in again with the same account.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sign out'),
            ),
          ],
        ),
      );
      if (confirm != true || !mounted) return;
      await ref.read(authRepositoryProvider).signOut();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not sign out. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('You')),
      body: onboarding.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(onboardingControllerProvider),
            child: const Text('Could not load profile. Retry'),
          ),
        ),
        data: (state) {
          final draft = state.record.draft;
          String display(String? value) =>
              (value ?? 'Not set').replaceAll('_', ' ');
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Your fitness profile',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              ListTile(
                title: const Text('Goal'),
                subtitle: Text(display(draft.goal)),
              ),
              ListTile(
                title: const Text('Experience'),
                subtitle: Text(display(draft.experience)),
              ),
              ListTile(
                title: const Text('Equipment'),
                subtitle: Text(display(draft.equipment)),
              ),
              ListTile(
                title: const Text('Training schedule'),
                subtitle: Text(
                  draft.trainingDays == null
                      ? 'Not set'
                      : '${draft.trainingDays} days per week',
                ),
              ),
              ListTile(
                title: const Text('Units'),
                subtitle: Text(
                  draft.units == 'imperial' ? 'Imperial' : 'Metric',
                ),
              ),
              if (state.record.pending)
                const ListTile(
                  leading: Icon(Icons.cloud_off_outlined),
                  title: Text('Profile saved on this device'),
                  subtitle: Text('Waiting to synchronize.'),
                ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () =>
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ExerciseLibraryScreen(),
                      ),
                    ),
                child: const Text('Exercise library'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () =>
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ExportScreen(),
                      ),
                    ),
                child: const Text('Export data'),
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: busy
                    ? null
                    : () => Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const OnboardingPage(editing: true),
                        ),
                      ),
                child: const Text('Edit profile'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: busy ? null : _signOut,
                child: const Text('Sign out'),
              ),
            ],
          );
        },
      ),
    );
  }
}
