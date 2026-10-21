import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/app/theme/app_radii.dart';
import 'package:liftflow/app/theme/app_shadows.dart';

class LiftFlowCard extends StatelessWidget {
  const LiftFlowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.backgroundColor = AppColors.surface,
    this.borderColor = AppColors.divider,
    this.borderRadius = AppRadii.card,
    this.showShadow = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color backgroundColor;
  final Color borderColor;
  final double borderRadius;
  final bool showShadow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor),
      boxShadow: showShadow ? AppShadows.card : null,
    );

    final content = Container(
      margin: margin,
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    return onTap == null
        ? ExcludeSemantics(excluding: false, child: content)
        : content;
  }
}
