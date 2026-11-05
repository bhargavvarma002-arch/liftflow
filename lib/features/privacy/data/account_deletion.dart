import 'package:drift/drift.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RecentSignInRequired implements Exception {
  const RecentSignInRequired();
}

abstract interface class AccountDeletionGateway {
  Future<void> delete(String userId);
}

class SupabaseAccountDeletionGateway implements AccountDeletionGateway {
  const SupabaseAccountDeletionGateway(this.client);
  final SupabaseClient? client;
  @override
  Future<void> delete(String userId) async {
    final connection = client;
    final session = connection?.auth.currentSession;
    if (connection == null || session?.user.id != userId) {
      throw StateError('Sign in to delete this account.');
    }
    try {
      final response = await connection.functions
          .invoke(
            'delete-account',
            body: {'confirmation': 'DELETE'},
            headers: {'Authorization': 'Bearer ${session!.accessToken}'},
          )
          .timeout(const Duration(seconds: 25));
      if (response.status != 200 ||
          response.data is! Map ||
          response.data['deleted'] != true) {
        throw StateError('Deletion was not confirmed.');
      }
    } on FunctionException catch (e) {
      if (e.status == 403) throw const RecentSignInRequired();
      rethrow;
    }
  }
}

/// Keep a local deletion marker so late network callbacks cannot recreate an
/// account's documents or onboarding draft after successful server deletion.
Future<void> purgeDeletedLocalAccount(AppDatabase db, String userId) async {
  // Commit the marker first: even if cleanup fails, late responses cannot write
  // account data back. Retrying cleanup is safe and only targets this UUID.
  await db
      .into(db.localSyncStates)
      .insertOnConflictUpdate(
        LocalSyncStatesCompanion.insert(
          userId: userId,
          blocked: const Value(true),
        ),
      );
  await db.transaction(() async {
    final custom =
        await (db.select(db.userDocuments)..where(
              (t) => t.userId.equals(userId) & t.kind.equals('custom_exercise'),
            ))
            .get();
    await (db.delete(
      db.workoutSessions,
    )..where((t) => t.userId.equals(userId))).go();
    await (db.delete(
      db.workoutPlans,
    )..where((t) => t.userId.equals(userId))).go();
    await (db.delete(
      db.syncOutboxEntries,
    )..where((t) => t.userId.equals(userId))).go();
    await (db.delete(
      db.userDocuments,
    )..where((t) => t.userId.equals(userId))).go();
    await (db.delete(
      db.localOnboardingDrafts,
    )..where((t) => t.userId.equals(userId))).go();
    for (final exercise in custom) {
      final planned =
          await (db.select(db.workoutPlanExercises)
                ..where((t) => t.exerciseCatalogId.equals(exercise.id))
                ..limit(1))
              .getSingleOrNull();
      final logged =
          await (db.select(db.sessionExercises)
                ..where((t) => t.exerciseCatalogId.equals(exercise.id))
                ..limit(1))
              .getSingleOrNull();
      if (planned == null && logged == null) {
        await (db.delete(
          db.exerciseDefinitions,
        )..where((t) => t.catalogEntryId.equals(exercise.id))).go();
        await (db.delete(
          db.exerciseCatalogEntries,
        )..where((t) => t.id.equals(exercise.id))).go();
      }
    }
  });
}
