import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/core/formatting/weight_formatter.dart';
import 'package:liftflow/features/workout/domain/models/logged_set.dart';

class SetLoggingRow extends StatelessWidget {
  const SetLoggingRow({
    super.key,
    required this.setNumber,
    required this.targetReps,
    required this.targetWeightKg,
    required this.isCurrent,
    this.loggedSet,
    this.imperial = false,
    this.isExternalLoad = true,
  });

  final int setNumber;
  final int targetReps;
  final double targetWeightKg;
  final bool isCurrent;
  final LoggedSet? loggedSet;
  final bool imperial;
  final bool isExternalLoad;

  @override
  Widget build(BuildContext context) {
    final isComplete = loggedSet != null;
    final backgroundColor = isComplete
        ? AppColors.paleTeal
        : isCurrent
        ? AppColors.paleBlue
        : AppColors.surface;
    final borderColor = isComplete
        ? AppColors.teal
        : isCurrent
        ? AppColors.blue
        : AppColors.border;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isComplete ? AppColors.teal : AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor),
            ),
            child: isComplete
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                : Text(
                    '$setNumber',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isComplete ? '${loggedSet!.reps} reps' : '$targetReps reps',
              style: const TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            isExternalLoad
                ? formatWeight(
                    loggedSet?.weightKg ?? targetWeightKg,
                    imperial: imperial,
                  )
                : 'Bodyweight',
            style: TextStyle(
              color: isComplete ? AppColors.teal : AppColors.secondaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
