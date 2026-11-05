String formatWeight(double weightKg, {bool imperial = false}) {
  if (imperial) {
    final pounds = weightKg * 2.20462262185;
    return '${pounds.toStringAsFixed(1).replaceFirst(RegExp(r"\.0$"), "")} lb';
  }
  final isWholeNumber = weightKg == weightKg.roundToDouble();
  return isWholeNumber
      ? '${weightKg.toInt()} kg'
      : '${weightKg.toStringAsFixed(1)} kg';
}

String formatVolume(double volumeKg, {bool imperial = false}) {
  if (imperial) {
    final pounds = volumeKg * 2.20462262185;
    return pounds >= 1000
        ? '${(pounds / 1000).toStringAsFixed(pounds >= 10000 ? 0 : 1)}k lb'
        : '${pounds.toStringAsFixed(0)} lb';
  }
  if (volumeKg >= 1000) {
    final tonnes = volumeKg / 1000;
    return '${tonnes.toStringAsFixed(tonnes >= 10 ? 0 : 1)}k kg';
  }
  return '${volumeKg.toStringAsFixed(0)} kg';
}
