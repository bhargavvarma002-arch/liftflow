import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/premium/application/premium_controller.dart';
import 'package:liftflow/features/privacy/data/account_deletion.dart';
import 'package:liftflow/features/settings/application/settings_providers.dart';
import 'package:liftflow/features/settings/domain/app_preferences.dart';

final accountDeletionGatewayProvider = Provider<AccountDeletionGateway>(
  (ref) => SupabaseAccountDeletionGateway(ref.watch(supabaseClientProvider)),
);

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});
  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final confirmation = TextEditingController();
  bool busy = false;
  bool serverDeleted = false;
  String? message;
  @override
  void dispose() {
    confirmation.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (busy || confirmation.text != 'DELETE') return;
    final auth = ref.read(authRepositoryProvider);
    final userId = auth.currentUser?.id;
    if (userId == null) return;
    final db = ref.read(appDatabaseProvider);
    final gateway = ref.read(accountDeletionGatewayProvider);
    final cache = ref.read(entitlementCacheProvider);
    final reminders = ref.read(reminderGatewayProvider);
    setState(() {
      busy = true;
      message = null;
    });
    try {
      if (!serverDeleted) {
        await gateway.delete(userId);
        if (mounted) setState(() => serverDeleted = true);
      }
      // This cleanup always targets the captured UUID, even if the SDK switches
      // accounts while the server request is in flight.
      await purgeDeletedLocalAccount(db, userId);
      await cache.remove(userId);
      if (auth.currentUser?.id == userId) {
        try {
          await reminders.apply(const AppPreferences());
        } catch (_) {
          /* Logout listener also clears the old schedule. */
        }
        await auth.signOut();
      }
      if (mounted) {
        setState(() => message = 'Account deleted. You can return to sign-in.');
      }
    } on RecentSignInRequired {
      if (mounted) {
        setState(
          () => message = 'Sign out and sign in with Google or Apple again, then return here within 10 minutes to confirm deletion.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => message = serverDeleted
              ? 'The server confirmed deletion. Local cleanup did not finish; keep this screen open and retry cleanup.'
              : 'Account deletion could not be confirmed. Your local data has been kept. Check your connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Delete account')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Permanently delete your LiftFlow account',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        const Text(
          'This deletes your LiftFlow sign-in account and cloud profile, workouts, plans and measurements. After server confirmation, this device’s account data is removed too. This cannot be undone. Export your information first.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Your Google or Apple account will remain. Deleting LiftFlow does not cancel a store subscription: manage or cancel it in Apple App Store or Google Play first. Other devices must reconnect and sign out to clear their local copies; provider billing records follow the provider’s retention rules.',
        ),
        const SizedBox(height: 16),
        TextField(
          controller: confirmation,
          enabled: !busy && !serverDeleted,
          decoration: const InputDecoration(
            labelText: 'Type DELETE to confirm',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: busy || confirmation.text != 'DELETE' ? null : _delete,
          child: Text(
            busy
                ? 'Please wait…'
                : serverDeleted
                ? 'Retry local cleanup'
                : 'Permanently delete account',
          ),
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(message!),
          ),
      ],
    ),
  );
}
