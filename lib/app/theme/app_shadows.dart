import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_colors.dart';

abstract final class AppShadows {
  static const card = <BoxShadow>[
    BoxShadow(color: Color(0x52000000), blurRadius: 24, offset: Offset(0, 12)),
  ];

  static const limeFocus = <BoxShadow>[
    BoxShadow(color: Color(0x3DC8FF00), blurRadius: 24, spreadRadius: 1),
  ];

  static BoxShadow tinted(Color color) => BoxShadow(
    color: color.withValues(alpha: 0.18),
    blurRadius: 22,
    offset: const Offset(0, 10),
  );

  static const divider = BorderSide(color: AppColors.divider);
}
