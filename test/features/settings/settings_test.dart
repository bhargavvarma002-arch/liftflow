import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/features/settings/application/settings_providers.dart';
import 'package:liftflow/features/settings/data/local_reminders.dart';
import 'package:liftflow/features/settings/domain/app_preferences.dart';
import 'package:liftflow/features/settings/presentation/settings_screen.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class _Reminders implements ReminderGateway {
  bool allowed = false;
  final applied = <AppPreferences>[];
  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<void> apply(AppPreferences p) async {
    applied.add(p);
  }
}

void main() {
  test('preferences reject invalid schedule and preserve canonical data', () {
    final p = AppPreferences.fromJson(const {
      'rest_seconds': 120,
      'haptics': false,
      'reminder_days': [1, 5],
      'reminder_hour': 7,
      'reminder_minute': 30,
    });
    expect(AppPreferences.fromJson(p.toJson()).reminderDays, {1, 5});
    expect(p.haptics, isFalse);
    expect(
      () => AppPreferences.fromJson(const {
        'reminder_days': [8],
      }),
      throwsFormatException,
    );
    expect(
      () => AppPreferences.fromJson(const {'rest_seconds': -1}),
      throwsFormatException,
    );
  });
  test(
    'weekly reminder retains local clock time through DST and rolls past today',
    () {
      tzdata.initializeTimeZones();
      final location = tz.getLocation('America/New_York');
      final before = tz.TZDateTime(location, 2026, 3, 7, 19);
      final next = nextReminder(before, DateTime.sunday, 18, 30);
      expect(
        [next.year, next.month, next.day, next.hour, next.minute],
        [2026, 3, 8, 18, 30],
      );
      expect(next.timeZoneOffset, const Duration(hours: -4));
      final following = nextReminder(next, DateTime.sunday, 18, 30);
      expect(following.day, 15);
    },
  );
  testWidgets('settings persist; denied reminders never become enabled', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final store = UserDocumentStore(database: db, userId: 'account-a');
    final reminders = _Reminders();
    final container = ProviderContainer(
      overrides: [
        accountDocumentsProvider.overrideWithValue(store),
        reminderGatewayProvider.overrideWithValue(reminders),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.dark, home: const SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Haptic feedback'));
    await tester.pumpAndSettle();
    final saved = (await store.get('settings', preferencesId('account-a')))!;
    expect(saved.payload['haptics'], isFalse);
    await tester.scrollUntilVisible(
      find.widgetWithText(FilterChip, 'Mon'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Mon'));
    await tester.pumpAndSettle();
    expect(
      (await store.get(
        'settings',
        preferencesId('account-a'),
      ))!.payload['reminder_days'],
      isEmpty,
    );
    expect(find.textContaining('Could not save settings.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    reminders.allowed = true;
    await tester.tap(find.widgetWithText(FilterChip, 'Mon'));
    await tester.pumpAndSettle();
    expect(
      (await store.get(
        'settings',
        preferencesId('account-a'),
      ))!.payload['reminder_days'],
      [1],
    );
    expect(reminders.applied.last.reminderDays, {1});
    final other = UserDocumentStore(database: db, userId: 'account-b');
    expect(await other.all('settings'), isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await db.close();
  });
}
