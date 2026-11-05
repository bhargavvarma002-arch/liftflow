class BodyMeasurement {
  BodyMeasurement({required this.date, required this.weightKg}) {
    if (!weightKg.isFinite || weightKg < 20 || weightKg > 500) {
      throw const FormatException(
        'Weight must be between 20 and 500 kg (44–1102 lb).',
      );
    }
    if (date.hour != 0 || date.minute != 0 || date.second != 0) {
      throw const FormatException('Use a calendar date.');
    }
  }
  final DateTime date;
  final double weightKg;
  String get dateKey =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  Map<String, dynamic> toJson() => {'date': dateKey, 'weight_kg': weightKg};
  factory BodyMeasurement.fromJson(Map<String, dynamic> json) =>
      BodyMeasurement(
        date: DateTime.parse(json['date'] as String),
        weightKg: (json['weight_kg'] as num).toDouble(),
      );
}
