import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:liftflow/features/settings/domain/app_preferences.dart';

abstract interface class ReminderGateway {
  Future<bool> requestPermission();
  Future<void> apply(AppPreferences preferences);
}

/// Calendar-based construction keeps a reminder at the selected local clock
/// time across daylight-saving changes. No exact-alarm permission is needed.
tz.TZDateTime nextReminder(
  tz.TZDateTime now,
  int weekday,
  int hour,
  int minute,
) {
  var day = now.day + (weekday - now.weekday + 7) % 7;
  var result = tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    day,
    hour,
    minute,
  );
  if (!result.isAfter(now)) {
    day += 7;
    result = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      day,
      hour,
      minute,
    );
  }
  return result;
}

class NativeReminderGateway implements ReminderGateway {
  final plugin = FlutterLocalNotificationsPlugin();
  Future<void>? initialized;
  Future<void> _tail = Future.value();
  Future<void> _initialize() => initialized ??= () async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      throw UnsupportedError('Mobile reminders only.');
    }
    tzdata.initializeTimeZones();
    tz.setLocalLocation(
      tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier),
    );
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }();
  @override
  Future<bool> requestPermission() async {
    await _initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    return await plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true) ??
        false;
  }

  @override
  Future<void> apply(AppPreferences preferences) {
    final result = _tail
        .catchError((Object _) {})
        .then((_) => _apply(preferences));
    _tail = result;
    return result;
  }

  Future<void> _apply(AppPreferences preferences) async {
    await _initialize();
    for (var day = 1; day <= 7; day++) {
      await plugin.cancel(id: 100 + day);
    }
    if (preferences.reminderDays.isNotEmpty) {
      final allowed = defaultTargetPlatform == TargetPlatform.android
          ? await plugin
                    .resolvePlatformSpecificImplementation<
                      AndroidFlutterLocalNotificationsPlugin
                    >()
                    ?.areNotificationsEnabled() ??
                false
          : (await plugin
                        .resolvePlatformSpecificImplementation<
                          IOSFlutterLocalNotificationsPlugin
                        >()
                        ?.checkPermissions())
                    ?.isEnabled ??
                false;
      if (!allowed) throw StateError('Notification permission is required.');
    }
    for (final day in preferences.reminderDays) {
      await plugin.zonedSchedule(
        id: 100 + day,
        title: 'Time to train',
        body: 'Your workout is ready when you are.',
        scheduledDate: nextReminder(
          tz.TZDateTime.now(tz.local),
          day,
          preferences.reminderHour,
          preferences.reminderMinute,
        ),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'training_reminders',
            'Training reminders',
            channelDescription: 'Your optional weekly workout reminders',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }
}
