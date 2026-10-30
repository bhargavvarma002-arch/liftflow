import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/core/database/app_database.dart';

void main() {
  test('delayed acknowledgements cannot undo newer confirmations', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final documents = UserDocumentStore(
      database: database,
      userId: 'account-a',
    );
    await documents.put('settings', 'settings-id', {'units': 'metric'});
    await documents.put('settings', 'settings-id', {'units': 'imperial'});
    final operations = await database.select(database.syncOutboxEntries).get();
    final first = operations.singleWhere((o) => o.entityRevision == 1);
    final second = operations.singleWhere((o) => o.entityRevision == 2);
    await documents.acknowledge(second.operationId, 2);
    await documents.acknowledge(first.operationId, 1);
    final current = await documents.get('settings', 'settings-id');
    expect(current!.payload['units'], 'imperial');
    expect(current.remoteRevision, 2);
    expect(current.pending, isFalse);
  });
  test(
    'acknowledging a prior save does not discard a newer local edit',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final documents = UserDocumentStore(
        database: database,
        userId: 'account-a',
      );
      await documents.put('settings', 'settings-id', {'units': 'metric'});
      final operation =
          (await database.select(database.syncOutboxEntries).get()).single;
      await documents.put('settings', 'settings-id', {'units': 'imperial'});
      await documents.acknowledge(operation.operationId, 1);
      final current = await documents.get('settings', 'settings-id');
      expect(current!.payload['units'], 'imperial');
      expect(current.remoteRevision, 1);
      expect(current.pending, isTrue);
      await expectLater(
        documents.applyRemote(
          kind: 'settings',
          id: 'settings-id',
          payload: {'units': 'metric'},
          revision: 2,
          deleted: false,
        ),
        throwsA(isA<DocumentConflict>()),
      );
    },
  );
}
