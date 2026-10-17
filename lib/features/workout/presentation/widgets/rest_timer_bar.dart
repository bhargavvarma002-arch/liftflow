import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/core/formatting/duration_formatter.dart';

class RestTimerBar extends StatelessWidget {
  const RestTimerBar({
    super.key,
    required this.remaining,
    required this.onSkip,
    required this.onUndo,
    required this.canUndo,
  });

  final Duration remaining;
  final VoidCallback onSkip;
  final VoidCallback onUndo;
  final bool canUndo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: AppColors.paleTeal,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: AppColors.teal, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Rest ${formatTimer(remaining)}',
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (canUndo) TextButton(onPressed: onUndo, child: const Text('Undo')),
          TextButton(onPressed: onSkip, child: const Text('Skip')),
        ],
      ),
    );
  }
}
