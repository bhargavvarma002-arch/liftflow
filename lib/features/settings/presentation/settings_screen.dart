import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:liftflow/features/onboarding/presentation/onboarding_page.dart';
import 'package:liftflow/features/settings/application/settings_providers.dart';
import 'package:liftflow/features/settings/domain/app_preferences.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool busy = false;
  Future<void> _save(AppPreferences next, {bool permission = false}) async {
    if (busy) return;
    final store = ref.read(accountDocumentsProvider);
    if (store == null) return;
    setState(() => busy = true);
    try {
      final gateway = ref.read(reminderGatewayProvider);
      if (permission && !await gateway.requestPermission()) {
        throw StateError('Permission denied');
      }
      if (!mounted ||
          ref.read(accountDocumentsProvider)?.userId != store.userId) {
        return;
      }
      await store.put('settings', preferencesId(store.userId), next.toJson());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save settings. For reminders, check notification permission and try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('App settings')),
    body: ref
        .watch(appPreferencesProvider)
        .when(
          skipLoadingOnReload: false,
          skipLoadingOnRefresh: false,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(appPreferencesProvider),
              child: const Text('Could not load settings. Retry'),
            ),
          ),
          data: (p) {
            AppPreferences next({
              int? rest,
              bool? haptics,
              bool? clock,
              Set<int>? days,
              TimeOfDay? time,
            }) => AppPreferences(
              restSeconds: rest ?? p.restSeconds,
              haptics: haptics ?? p.haptics,
              use24Hour: clock ?? p.use24Hour,
              reminderDays: days ?? p.reminderDays,
              reminderHour: time?.hour ?? p.reminderHour,
              reminderMinute: time?.minute ?? p.reminderMinute,
            );
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Settings are saved for this account on this device and queued for synchronization.',
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Measurement units'),
                  subtitle: const Text(
                    'Edit Metric/Imperial in your fitness profile. Saved weights remain in kilograms internally.',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    final owner = ref.read(accountDocumentsProvider)?.userId;
                    if (owner == null) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => AccountBoundScreen(
                          userId: owner,
                          child: const OnboardingPage(editing: true),
                        ),
                      ),
                    );
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Haptic feedback'),
                  value: p.haptics,
                  onChanged: busy ? null : (v) => _save(next(haptics: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('24-hour time'),
                  value: p.use24Hour,
                  onChanged: busy ? null : (v) => _save(next(clock: v)),
                ),
                DropdownButtonFormField<int>(
                  key: ValueKey(p.restSeconds),
                  initialValue: p.restSeconds,
                  decoration: const InputDecoration(
                    labelText: 'Default rest for new quick workouts',
                  ),
                  items: [
                    for (final seconds in ({
                      0,
                      30,
                      60,
                      90,
                      120,
                      180,
                      300,
                      p.restSeconds,
                    }.toList()..sort()))
                      DropdownMenuItem(
                        value: seconds,
                        child: Text(seconds == 0 ? 'Off' : '$seconds seconds'),
                      ),
                  ],
                  onChanged: busy ? null : (v) => _save(next(rest: v)),
                ),
                const SizedBox(height: 24),
                Text(
                  'Optional training reminders',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (ref.watch(reminderStateProvider).hasError)
                  const Text(
                    'Reminder scheduling is unavailable. Check notification settings and retry.',
                  ),
                const Text(
                  'Choose days to enable reminders. Android delivery is approximate; battery settings can delay it. No workout details appear on your lock screen.',
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var day = 1; day <= 7; day++)
                      FilterChip(
                        label: Text(
                          const [
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            'Sun',
                          ][day - 1],
                        ),
                        selected: p.reminderDays.contains(day),
                        onSelected: busy
                            ? null
                            : (on) {
                                final days = {...p.reminderDays};
                                if (on) {
                                  days.add(day);
                                } else {
                                  days.remove(day);
                                }
                                _save(next(days: days), permission: on);
                              },
                      ),
                  ],
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reminder time'),
                  subtitle: Text(
                    MaterialLocalizations.of(context).formatTimeOfDay(
                      TimeOfDay(hour: p.reminderHour, minute: p.reminderMinute),
                      alwaysUse24HourFormat: p.use24Hour,
                    ),
                  ),
                  onTap: busy
                      ? null
                      : () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(
                              hour: p.reminderHour,
                              minute: p.reminderMinute,
                            ),
                          );
                          if (time != null && mounted) {
                            await _save(next(time: time));
                          }
                        },
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Appearance'),
                  subtitle: Text('LiftFlow dark theme'),
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Privacy'),
                  subtitle: Text(
                    'No analytics collection is enabled. Workout notes are excluded from AI requests and achievement cards.',
                  ),
                ),
              ],
            );
          },
        ),
  );
}
