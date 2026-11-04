import 'package:liftflow/core/database/app_database.dart';

Future<void> ensureLocalAccountActive(
  AppDatabase database,
  String userId,
) async {
  final row = await (database.select(
    database.localSyncStates,
  )..where((t) => t.userId.equals(userId))).getSingleOrNull();
  if (row?.blocked == true) {
    throw StateError('This account was deleted from this device.');
  }
}
