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
import 'package:liftflow/features/exercises/presentation/exercise_library_screen.dart';

void main() {
  testWidgets('custom exercise saves locally for the active account', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final auth = _Auth();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          authRepositoryProvider.overrideWithValue(auth),
          authUserProvider.overrideWith(
            (ref) => Stream.value(auth.currentUser),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const ExerciseLibraryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add custom exercise'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Exercise name'),
      'Custom push',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Primary muscle'),
      'Chest',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Instructions'),
      'Move slowly and stop if painful.',
    );
    await tester.ensureVisible(find.text('Save exercise'));
    await tester.tap(find.text('Save exercise'));
    await tester.pumpAndSettle();
    final a = UserDocumentStore(database: db, userId: 'account-a');
    final b = UserDocumentStore(database: db, userId: 'account-b');
    expect(
      (await a.all('custom_exercise')).single.payload['name'],
      'Custom push',
    );
    expect(await b.all('custom_exercise'), isEmpty);
    expect(
      (await db.select(db.syncOutboxEntries).get()).single.entityType,
      'custom_exercise',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
  });
}

class _Auth extends UnconfiguredAuthRepository {
  @override
  AuthUser? get currentUser => const AuthUser(id: 'account-a');
  @override
  bool get isConfigured => true;
}
