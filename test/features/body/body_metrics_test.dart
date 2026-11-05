import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/features/body/domain/body_measurement.dart';
import 'package:liftflow/features/body/presentation/body_metrics_screen.dart';
import 'package:liftflow/features/settings/application/settings_providers.dart';

void main() {
  test('body measurements reject invalid and non-finite weights', () {
    for (final value in [double.nan, double.infinity, 0.0, 501.0]) {
      expect(
        () => BodyMeasurement(date: DateTime(2026, 10, 30), weightKg: value),
        throwsFormatException,
      );
    }
  });
  testWidgets(
    'body weight converts units once, edits same day and tombstones deletion',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final store = UserDocumentStore(database: db, userId: 'account-a');
      final container = ProviderContainer(
        overrides: [accountDocumentsProvider.overrideWithValue(store)],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const BodyMetricsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Body weight (kg)'),
        '80',
      );
      await tester.tap(find.text('lb'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save weight'));
      await tester.pumpAndSettle();
      var items = await store.all('body');
      expect(items, hasLength(1));
      expect(items.single.payload['weight_kg'], closeTo(80, 0.00001));
      await tester.enterText(
        find.widgetWithText(TextField, 'Body weight (lb)'),
        '180',
      );
      await tester.tap(find.text('Save weight'));
      await tester.pumpAndSettle();
      items = await store.all('body');
      expect(items, hasLength(1));
      expect(items.single.revision, 2);
      expect(items.single.payload['weight_kg'], closeTo(81.6466, 0.001));
      expect(
        await UserDocumentStore(database: db, userId: 'account-b').all('body'),
        isEmpty,
      );
      await tester.scrollUntilVisible(
        find.byTooltip('Delete measurement'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.tap(find.byTooltip('Delete measurement'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(await store.all('body'), isEmpty);
      expect((await store.get('body', items.single.id))!.deleted, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await db.close();
    },
  );
}
