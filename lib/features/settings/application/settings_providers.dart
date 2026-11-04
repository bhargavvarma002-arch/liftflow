import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/settings/domain/app_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:liftflow/features/settings/data/local_reminders.dart';

String preferencesId(String userId) =>
    const Uuid().v5(Namespace.url.value, 'liftflow:$userId:settings');
final accountDocumentsProvider = Provider<UserDocumentStore?>((ref) {
  final owner = ref.watch(authUserProvider).asData?.value?.id;
  return owner == null
      ? null
      : UserDocumentStore(
          database: ref.watch(appDatabaseProvider),
          userId: owner,
        );
});
final appPreferencesProvider = StreamProvider<AppPreferences>((ref) async* {
  final store = ref.watch(accountDocumentsProvider);
  if (store == null) {
    yield const AppPreferences();
    return;
  }
  await for (final items in store.watchAll('settings')) {
    final current = items
        .where((d) => d.id == preferencesId(store.userId))
        .firstOrNull;
    yield current == null
        ? const AppPreferences()
        : AppPreferences.fromJson(current.payload);
  }
});

final reminderGatewayProvider = Provider<ReminderGateway>(
  (ref) => NativeReminderGateway(),
);
final reminderStateProvider = FutureProvider<void>((ref) async {
  // Loading/sign-out clears the old account's scheduled notifications. The
  // gateway serializes updates, including delayed platform calls.
  final preferences =
      ref.watch(appPreferencesProvider).asData?.value ?? const AppPreferences();
  await ref.watch(reminderGatewayProvider).apply(preferences);
});
