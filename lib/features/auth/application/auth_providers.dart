import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/features/auth/data/supabase_auth_repository.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => const UnconfiguredAuthRepository(),
);

final authSetupMessageProvider = Provider<String>(
  (ref) =>
      'Account setup needed. Sign-in will be available once setup is complete.',
);

class AuthCallbackError extends Notifier<String?> {
  @override
  String? build() => null;
  void clear() => state = null;
  void failed() => state =
      'Sign-in could not be confirmed. Return to Google or Apple and try again.';
}

final authCallbackErrorProvider = NotifierProvider<AuthCallbackError, String?>(
  AuthCallbackError.new,
);

final authUserProvider = StreamProvider<AuthUser?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final changes = StreamController<AuthUser?>();
  // Subscribe before reading the restored identity so a sign-out or callback
  // cannot be lost between yielding the initial value and attaching a listener.
  final subscription = repository.authStateChanges.listen(
    changes.add,
    onError: (Object _, StackTrace _) {
      if (!ref.mounted) return;
      ref.read(authCallbackErrorProvider.notifier).failed();
      // OAuth cancellation/malformed callbacks must not poison the identity
      // stream or erase an independently restored, SDK-validated session.
      changes.add(repository.currentUser);
    },
    onDone: changes.close,
  );
  changes.add(repository.currentUser);
  ref.onDispose(() {
    unawaited(subscription.cancel());
    unawaited(changes.close());
  });
  return changes.stream;
});

final authAppleEnabledProvider = Provider<bool>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository is SupabaseAuthRepository && repository.appleEnabled;
});
