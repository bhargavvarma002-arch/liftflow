import 'package:flutter/material.dart';
import 'package:liftflow/shared/design_system/primary_lime_button.dart';

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return PrimaryLimeButton(
      key: ValueKey(label),
      label: label,
      icon: icon,
      onPressed: onPressed,
      isLoading: isLoading,
    );
  }
}
