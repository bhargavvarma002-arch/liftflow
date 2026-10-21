import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:liftflow/app/router/app_route_paths.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/app/theme/app_spacing.dart';
import 'package:liftflow/shared/design_system/app_state_view.dart';
import 'package:liftflow/shared/design_system/liftflow_brand_mark.dart';
import 'package:liftflow/shared/design_system/liftflow_scaffold.dart';
import 'package:liftflow/shared/design_system/primary_lime_button.dart';

class FoundationDestinationScreen extends StatelessWidget {
  const FoundationDestinationScreen({
    super.key,
    required this.title,
    required this.message,
    this.showBackButton = false,
  });

  final String title;
  final String message;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return LiftFlowScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.large),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                const LiftFlowBrandMark(size: 68, showGlow: false),
                const SizedBox(height: AppSpacing.large),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.regular),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: AppColors.textSecondary),
                ),
                if (showBackButton) ...[
                  const SizedBox(height: AppSpacing.xLarge),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryLimeButton(
                      label: 'Back to Welcome',
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => context.go(AppRoutePaths.welcome),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProgressFoundationScreen extends StatelessWidget {
  const ProgressFoundationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LiftFlowScaffold(
      body: EmptyState(
        title: 'Progress starts with your first workout',
        message: 'Your measured training trends will appear here after you log real sets.',
        icon: Icons.trending_up_rounded,
      ),
    );
  }
}

class ProfileFoundationScreen extends StatelessWidget {
  const ProfileFoundationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LiftFlowScaffold(
      body: EmptyState(
        title: 'Your profile is not configured yet',
        message: 'Account, plan, units, timer, and subscription settings will appear after setup.',
        icon: Icons.person_outline_rounded,
      ),
    );
  }
}
