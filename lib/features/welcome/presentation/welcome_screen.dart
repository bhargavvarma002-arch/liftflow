import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:liftflow/app/router/app_route_paths.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/app/theme/app_radii.dart';
import 'package:liftflow/app/theme/app_spacing.dart';
import 'package:liftflow/shared/design_system/liftflow_brand_mark.dart';
import 'package:liftflow/shared/design_system/primary_lime_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: _WelcomeBackdrop()),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                        child: const _WelcomeContent(),
                      ),
                    ),
                    const _WelcomeActions(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeBackdrop extends StatelessWidget {
  const _WelcomeBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.92),
          radius: 0.9,
          colors: [Color(0x66465B00), AppColors.background],
          stops: [0, 0.72],
        ),
      ),
    );
  }
}

class _WelcomeContent extends StatelessWidget {
  const _WelcomeContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const LiftFlowBrandMark(),
        const SizedBox(height: 15),
        Text(
          'LIFTFLOW',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(letterSpacing: 2.1, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 30),
        const _WelcomeHeadline(),
        const SizedBox(height: 18),
        Text(
          'A focused strength companion built to make every set faster to log and every next target easier to understand.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 28),
        const _FeatureCard(
          icon: Icons.bolt_rounded,
          title: 'One-tap set logging',
          description: 'Suggested weight and reps are ready when you are.',
        ),
        const SizedBox(height: 10),
        const _FeatureCard(
          icon: Icons.trending_up_rounded,
          title: 'Smart progression targets',
          description: 'Conservative next steps based on completed training.',
        ),
        const SizedBox(height: 10),
        const _FeatureCard(
          icon: Icons.calendar_month_rounded,
          title: 'Training that fits your week',
          description:
              'Plans shaped around your goals, schedule, and equipment.',
        ),
      ],
    );
  }
}

class _WelcomeHeadline extends StatelessWidget {
  const _WelcomeHeadline();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.displaySmall;
    return Semantics(
      header: true,
      label: 'Lift smarter. Log faster. Progress consistently.',
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'LIFT SMARTER.\n', style: style),
              TextSpan(
                text: 'LOG FASTER.\n',
                style: style?.copyWith(color: AppColors.neonLime),
              ),
              TextSpan(text: 'PROGRESS\nCONSISTENTLY.', style: style),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 66),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadii.input),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.surfaceRaised,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.neonLime, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeActions extends StatelessWidget {
  const _WelcomeActions();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: PrimaryLimeButton(
                label: 'GET STARTED',
                icon: Icons.arrow_forward_rounded,
                onPressed: () =>
                    context.go('${AppRoutePaths.accountAccess}?mode=create'),
              ),
            ),
            const SizedBox(height: AppSpacing.xSmall),
            TextButton(
              onPressed: () =>
                  context.go('${AppRoutePaths.accountAccess}?mode=signin'),
              child: const Text('Already have an account? Sign In'),
            ),
          ],
        ),
      ),
    );
  }
}
