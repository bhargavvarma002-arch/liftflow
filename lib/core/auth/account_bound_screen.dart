import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';

/// Keeps a root-navigator route from displaying the previous account after
/// sign-out or an account switch. The owner is captured when it opens.
class AccountBoundScreen extends ConsumerWidget {
  const AccountBoundScreen({
    super.key,
    required this.userId,
    required this.child,
  });
  final String userId;
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(authUserProvider).asData?.value?.id;
    if (active == userId) return child;
    return Scaffold(
      appBar: AppBar(),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Your account changed. Return to the app to continue.'),
        ),
      ),
    );
  }
}
