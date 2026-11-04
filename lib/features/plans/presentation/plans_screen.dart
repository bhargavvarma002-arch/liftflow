import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/exercises/application/exercise_catalog_provider.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/plans/domain/rules_plan_generator.dart';
import 'package:liftflow/features/premium/application/premium_controller.dart';
import 'package:liftflow/features/premium/presentation/membership_screen.dart';
import 'package:liftflow/features/workout/application/workout_providers.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});
  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  bool saving = false;
  Future<void> _save(List<WorkoutPlan> plans) async {
    if (saving || !ref.read(premiumAccessProvider)) return;
    final userId = ref.read(authRepositoryProvider).currentUser?.id;
    final store = ref.read(driftWorkoutStoreProvider);
    if (userId == null || store.userId != userId) return;
    final database = ref.read(appDatabaseProvider);
    setState(() => saving = true);
    try {
      await database.transaction(() async {
        for (final plan in plans) {
          if (!mounted ||
              ref.read(authRepositoryProvider).currentUser?.id != userId ||
              !ref.read(premiumAccessProvider)) {
            throw StateError('Account or entitlement changed.');
          }
          await store.savePlan(plan);
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Plan saved on this device. Cloud sync is not available yet.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save the plan. Check your membership and try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(authUserProvider).asData?.value?.id;
    final profile = ref.watch(onboardingControllerProvider);
    final catalog = ref.watch(exerciseCatalogProvider);
    final entitled = ref.watch(premiumAccessProvider);
    Widget body;
    if (profile.isLoading || catalog.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (userId == null ||
        profile.hasError ||
        catalog.hasError ||
        profile.asData == null ||
        catalog.asData == null) {
      body = const Center(
        child: Text('Sign in and complete your profile to preview a plan.'),
      );
    } else {
      final draft = profile.requireValue.record.draft;
      try {
        final start =
            DateTime.tryParse(draft.startDate ?? '') ?? DateTime.now();
        final plans = RulesPlanGenerator(catalog.requireValue)
            .generate(accountId: userId, profile: draft, startDate: start);
        body = ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Your plan preview',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'A four-week rules-based draft using your schedule and available equipment. Starting weights are yours to choose.',
            ),
            const SizedBox(height: 16),
            if (!entitled)
              const Text(
                'Saving a personalized plan requires a verified premium subscription. Free quick workouts remain available.',
              ),
            const SizedBox(height: 12),
            for (var i = 0; i < plans.length; i++) ...[
              if (i == 0 || i % (draft.trainingDays ?? 1) == 0)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    'Week ${i ~/ (draft.trainingDays ?? 1) + 1}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(plans[i].name),
                subtitle: Text(
                  '${MaterialLocalizations.of(context).formatShortDate(plans[i].scheduledDate)} · ${plans[i].estimatedDuration.inMinutes} min\n${plans[i].exercises.take(2).map((e) => e.name).join(', ')}',
                ),
                isThreeLine: true,
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: !entitled || saving ? null : () => _save(plans),
              child: Text(saving ? 'Saving…' : 'Save plan'),
            ),
            if (!entitled)
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const MembershipScreen(),
                  ),
                ),
                child: const Text('Explore premium'),
              ),
          ],
        );
      } on PlanGenerationFailure catch (error) {
        body = Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(error.message),
          ),
        );
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('My plan')),
      body: body,
    );
  }
}
