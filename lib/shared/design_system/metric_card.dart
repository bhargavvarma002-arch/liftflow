import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/shared/design_system/liftflow_card.dart';
import 'package:liftflow/shared/design_system/section_eyebrow.dart';

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    this.supportingText,
    this.icon,
    this.accentColor = AppColors.neonLime,
  });

  final String label;
  final String value;
  final String? supportingText;
  final IconData? icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<LiftFlowThemeTokens>()!;
    return LiftFlowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionEyebrow(label, color: accentColor, icon: icon),
          const SizedBox(height: 12),
          Text(value, style: tokens.metricTextStyle),
          if (supportingText != null) ...[
            const SizedBox(height: 6),
            Text(supportingText!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
