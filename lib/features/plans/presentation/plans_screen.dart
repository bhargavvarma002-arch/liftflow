import 'package:liftflow/core/auth/account_bound_screen.dart';
import 'package:liftflow/features/plans/presentation/routine_editor_screen.dart';
import 'package:liftflow/features/workout/presentation/screens/quick_workout_builder.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:liftflow/app/router/app_route_paths.dart';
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
  const PlansScreen({super.key, this.afterOnboarding = false});
  final bool afterOnboarding;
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
              'Plan saved on this device and queued for cloud synchronization.',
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

  Future<void> _manual({WorkoutPlan? existing, bool duplicate = false}) async {
    final owner = ref.read(authRepositoryProvider).currentUser?.id;
    if (owner == null) return;
    Widget bound(Widget child) =>
        AccountBoundScreen(userId: owner, child: child);
    final plan =
        existing ??
        await Navigator.push<WorkoutPlan>(
          context,
          MaterialPageRoute(
            builder: (_) =>
                bound(const QuickWorkoutBuilder(actionLabel: 'Use exercises')),
          ),
        );
    if (plan == null ||
        !mounted ||
        ref.read(authRepositoryProvider).currentUser?.id != owner) {
      return;
    }
    final imperial =
        ref
            .read(onboardingControllerProvider)
            .asData
            ?.value
            .record
            .draft
            .units ==
        'imperial';
    await Navigator.push(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => bound(
          RoutineEditorScreen(
            plan: plan,
            editing: existing != null && !duplicate,
            imperial: imperial,
          ),
        ),
      ),
    );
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
            ref
                .watch(savedWorkoutPlansProvider)
                .when(
                  skipLoadingOnReload: false,
                  skipLoadingOnRefresh: false,
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => TextButton(
                    onPressed: () => ref.invalidate(savedWorkoutPlansProvider),
                    child: const Text('Could not load saved routines. Retry'),
                  ),
                  data: (saved) => ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text('Saved routines (${saved.length})'),
                    children: [
                      for (final plan in saved)
                        ListTile(
                          title: Text(plan.name),
                          subtitle: Text(
                            'Version ${plan.version} · ${plan.exercises.length} exercises',
                          ),
                          onTap: () => _manual(existing: plan),
                          trailing: IconButton(
                            tooltip: 'Duplicate ${plan.name}',
                            icon: const Icon(Icons.copy_outlined),
                            onPressed: () =>
                                _manual(existing: plan, duplicate: true),
                          ),
                        ),
                    ],
                  ),
                ),
            const SizedBox(height: 16),
            Text(
              'Your plan preview',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'A four-week rules-based draft using your schedule and available equipment. Starting weights are yours to choose.',
            ),
            if (draft.constraints.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text(
                'Your written preferences and limitations are not applied automatically. Review the plan and avoid exercises that do not suit you.',
              ),
            ],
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
                    builder: (_) => AccountBoundScreen(
                      userId: userId,
                      child: const MembershipScreen(),
                    ),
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
      appBar: AppBar(
        title: const Text('My plan'),
        actions: [
          IconButton(
            tooltip: 'Create manual routine',
            onPressed: saving ? null : () => _manual(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: widget.afterOnboarding
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton(
                  onPressed: () => context.go(AppRoutePaths.today),
                  child: const Text('Continue to workouts'),
                ),
              ),
            )
          : null,
    );
  }
}
