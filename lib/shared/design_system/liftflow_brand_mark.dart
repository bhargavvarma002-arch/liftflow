import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/app/theme/app_shadows.dart';

class LiftFlowBrandMark extends StatelessWidget {
  const LiftFlowBrandMark({super.key, this.size = 76, this.showGlow = true});

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'LiftFlow logo',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(size * 0.28),
          border: Border.all(color: AppColors.surfaceHighest),
          boxShadow: showGlow ? AppShadows.limeFocus : null,
        ),
        padding: EdgeInsets.all(size * 0.2),
        child: CustomPaint(painter: const _LiftFlowMarkPainter()),
      ),
    );
  }
}

class _LiftFlowMarkPainter extends CustomPainter {
  const _LiftFlowMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.neonLime
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final left = Offset(size.width * 0.14, size.height * 0.82);
    final top = Offset(size.width * 0.5, size.height * 0.12);
    final right = Offset(size.width * 0.86, size.height * 0.82);
    canvas.drawPath(
      Path()
        ..moveTo(left.dx, left.dy)
        ..lineTo(top.dx, top.dy)
        ..lineTo(right.dx, right.dy),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.3, size.height * 0.58),
      Offset(size.width * 0.7, size.height * 0.58),
      paint,
    );

    final dotPaint = Paint()..color = AppColors.neonLime;
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.22),
      size.width * 0.055,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _LiftFlowMarkPainter oldDelegate) => false;
}
