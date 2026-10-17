String formatWeight(double weightKg) {
  final isWholeNumber = weightKg == weightKg.roundToDouble();
  return isWholeNumber
      ? '${weightKg.toInt()} kg'
      : '${weightKg.toStringAsFixed(1)} kg';
}

String formatVolume(double volumeKg) {
  if (volumeKg >= 1000) {
    final tonnes = volumeKg / 1000;
    return '${tonnes.toStringAsFixed(tonnes >= 10 ? 0 : 1)}k kg';
  }
  return '${volumeKg.toStringAsFixed(0)} kg';
}
