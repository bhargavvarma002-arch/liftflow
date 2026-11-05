import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_colors.dart';

class TrendValue {
  const TrendValue(this.date, this.value);
  final DateTime date;
  final double value;
}

/// Uses calendar-time spacing and actual measurements. The accompanying data
/// list keeps every point accessible to screen readers and large text users.
class TrainingTrendChart extends StatelessWidget {
  const TrainingTrendChart({
    super.key,
    required this.values,
    required this.unit,
  });
  final List<TrendValue> values;
  final String unit;
  @override
  Widget build(BuildContext context) {
    final points = values.where((p) => p.value.isFinite).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (points.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('No measurements in this period.'),
      );
    }
    final dates = MaterialLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label:
              '${points.length} recorded measurements. Values are listed below.',
          child: SizedBox(
            height: 160,
            width: double.infinity,
            child: CustomPaint(painter: _TrendPainter(points)),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(dates.formatShortDate(points.first.date.toLocal())),
            Text(dates.formatShortDate(points.last.date.toLocal())),
          ],
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('View chart data'),
          children: [
            for (final p in points)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(dates.formatShortDate(p.date.toLocal())),
                trailing: Text('${p.value.toStringAsFixed(1)} $unit'),
              ),
          ],
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter(this.points);
  final List<TrendValue> points;
  @override
  void paint(Canvas canvas, Size size) {
    const inset = 12.0;
    final width = math.max(0.0, size.width - inset * 2);
    final height = math.max(0.0, size.height - inset * 2);
    final low = points.map((p) => p.value).reduce(math.min);
    final high = points.map((p) => p.value).reduce(math.max);
    final span = high - low;
    final time = points.last.date.difference(points.first.date).inMicroseconds;
    final grid = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = inset + height * i / 3;
      canvas.drawLine(Offset(inset, y), Offset(inset + width, y), grid);
    }
    Offset position(TrendValue point) => Offset(
      inset +
          (time == 0
              ? width / 2
              : point.date.difference(points.first.date).inMicroseconds /
                    time *
                    width),
      inset + (span == 0 ? height / 2 : (high - point.value) / span * height),
    );
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final p = position(points[i]);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.neonLime
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
    for (final p in points) {
      canvas.drawCircle(position(p), 4, Paint()..color = AppColors.neonLime);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.points != points;
}
