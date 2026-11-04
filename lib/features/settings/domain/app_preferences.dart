class AppPreferences {
  const AppPreferences({
    this.restSeconds = 90,
    this.haptics = true,
    this.use24Hour = true,
    this.reminderDays = const {},
    this.reminderHour = 18,
    this.reminderMinute = 0,
  });
  final int restSeconds;
  final bool haptics;
  final bool use24Hour;
  final Set<int> reminderDays;
  final int reminderHour;
  final int reminderMinute;
  factory AppPreferences.fromJson(Map<String, dynamic> json) {
    final rest = json['rest_seconds'] as int? ?? 90;
    final hour = json['reminder_hour'] as int? ?? 18;
    final minute = json['reminder_minute'] as int? ?? 0;
    final days = (json['reminder_days'] as List? ?? []).cast<int>().toSet();
    if (rest < 0 ||
        rest > 600 ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59 ||
        days.any((d) => d < 1 || d > 7)) {
      throw const FormatException('Invalid preferences.');
    }
    return AppPreferences(
      restSeconds: rest,
      haptics: json['haptics'] as bool? ?? true,
      use24Hour: json['use_24_hour'] as bool? ?? true,
      reminderDays: days,
      reminderHour: hour,
      reminderMinute: minute,
    );
  }
  Map<String, dynamic> toJson() => {
    'rest_seconds': restSeconds,
    'haptics': haptics,
    'use_24_hour': use24Hour,
    'reminder_days': reminderDays.toList()..sort(),
    'reminder_hour': reminderHour,
    'reminder_minute': reminderMinute,
  };
}
