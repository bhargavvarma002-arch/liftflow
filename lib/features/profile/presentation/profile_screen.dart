import 'package:liftflow/features/help/presentation/help_screen.dart';
import 'package:drift/drift.dart';
import 'package:liftflow/features/privacy/presentation/delete_account_screen.dart';
import 'package:liftflow/features/sync/presentation/sync_screen.dart';
import 'package:liftflow/features/body/presentation/body_metrics_screen.dart';
import 'package:liftflow/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/exercises/presentation/exercise_library_screen.dart';
import 'package:liftflow/features/export/presentation/export_screen.dart';
import 'package:liftflow/features/premium/presentation/membership_screen.dart';
import 'package:liftflow/features/plans/presentation/plans_screen.dart';
import 'package:liftflow/features/ai/presentation/ai_coach_screen.dart';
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
    final userId = ref.read(authRepositoryProvider).currentUser?.id;
    if (userId == null) return;
    setState(() => busy = true);
    try {
      final pendingProfile =
          ref.read(onboardingControllerProvider).asData?.value.record.pending ??
          false;
      final store = ref.read(driftWorkoutStoreProvider);
      final pendingWorkouts =
          await (store.database.select(store.database.syncOutboxEntries)
                ..where(
                  (t) =>
                      t.userId.equals(userId) & t.status.equals('synced').not(),
                )
                ..limit(1))
              .get();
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
      if (ref.read(authRepositoryProvider).currentUser?.id != userId) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your account changed. Please try again.'),
          ),
        );
        return;
      }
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

  void _open(Widget page) {
    final owner = ref.read(authRepositoryProvider).currentUser?.id;
    if (owner == null) return;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => AccountBoundScreen(userId: owner, child: page),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('You')),
      body: onboarding.when(
        skipLoadingOnReload: false,
        skipLoadingOnRefresh: false,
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
                onPressed: () => _open(const HelpScreen()),
                child: const Text('Help and privacy'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _open(const SyncScreen()),
                child: const Text('Cloud synchronization'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _open(const BodyMetricsScreen()),
                child: const Text('Body weight'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _open(const SettingsScreen()),
                child: const Text('App settings'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _open(const ExerciseLibraryScreen()),
                child: const Text('Exercise library'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _open(const ExportScreen()),
                child: const Text('Export data'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _open(const MembershipScreen()),
                child: const Text('Membership'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _open(const PlansScreen()),
                child: const Text('My plan'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _open(const AiCoachScreen()),
                child: const Text('Training guidance'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _open(const DeleteAccountScreen()),
                child: const Text('Delete account'),
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: busy
                    ? null
                    : () => _open(const OnboardingPage(editing: true)),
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
