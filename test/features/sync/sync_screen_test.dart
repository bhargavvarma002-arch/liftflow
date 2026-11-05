import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/sync/application/sync_controller.dart';
import 'package:liftflow/features/sync/data/sync_transport.dart';
import 'package:liftflow/features/sync/presentation/sync_screen.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';

class _Auth extends UnconfiguredAuthRepository {
  @override
  AuthUser get currentUser =>
      const AuthUser(id: '11111111-1111-4111-8111-111111111111');
}

class _Cloud implements SyncTransport {
  final pushed = <String>[];
  @override
  Future<int> push({
    required String operationId,
    required String kind,
    required String id,
    required int baseRevision,
    required Map<String, dynamic> payload,
    required bool deleted,
  }) async {
    pushed.add(operationId);
    return baseRevision + 1;
  }

  @override
  Future<List<RemoteSyncRecord>> pull(int after) async => [];
  @override
  Future<RemoteSyncRecord> read(String kind, String id) async =>
      throw const SyncConflict();
}

void main() {
  testWidgets(
    'sync screen drains only the current account queue through real controller',
    (tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final auth = _Auth();
      final cloud = _Cloud();
      final store = DriftWorkoutStore(
        database: database,
        userId: auth.currentUser.id,
        seedDevelopmentFixture: false,
      );
      final docs = UserDocumentStore(
        database: database,
        userId: auth.currentUser.id,
      );
      await docs.put('body', '22222222-2222-4222-8222-222222222222', {
        'date': '2026-10-31',
        'weight_kg': 80,
      });
      final other = UserDocumentStore(
        database: database,
        userId: 'other-account',
      );
      await other.put('body', '33333333-3333-4333-8333-333333333333', {
        'date': '2026-10-31',
        'weight_kg': 90,
      });
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          driftWorkoutStoreProvider.overrideWithValue(store),
          authRepositoryProvider.overrideWithValue(auth),
          authUserProvider.overrideWith(
            (ref) => Stream.value(auth.currentUser),
          ),
          syncTransportProvider.overrideWithValue(cloud),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(theme: AppTheme.dark, home: const SyncScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pending operations: 0'), findsOneWidget);
      expect(cloud.pushed, hasLength(1));
      expect((await other.all('body')).single.pending, isTrue);
      expect(find.text('Sync now'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await database.close();
    },
  );
}
