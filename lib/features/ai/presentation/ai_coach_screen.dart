import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/features/ai/data/coach_gateway.dart';
import 'package:liftflow/features/ai/application/coach_provider.dart';
import 'package:liftflow/features/ai/domain/coach_suggestion.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/exercises/data/curated_exercises.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/premium/application/premium_controller.dart';
import 'package:liftflow/features/premium/presentation/membership_screen.dart';

class AiCoachScreen extends ConsumerStatefulWidget {
  const AiCoachScreen({super.key});
  @override
  ConsumerState<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends ConsumerState<AiCoachScreen> {
  String action = 'suggest';
  String exerciseId = curatedExercises.first.id;
  bool busy = false;
  CoachSuggestion? result;
  String? error;
  int generation = 0;
  Future<void> _request() async {
    final id = ref.read(authRepositoryProvider).currentUser?.id;
    if (busy || id == null || !ref.read(premiumAccessProvider)) return;
    final requestGeneration = generation;
    final selected = exerciseId;
    final draft = ref
        .read(onboardingControllerProvider)
        .asData
        ?.value
        .record
        .draft;
    final gateway = ref.read(coachGatewayProvider);
    setState(() {
      busy = true;
      result = null;
      error = null;
    });
    try {
      final response = await gateway.request(
        userId: id,
        action: action,
        exerciseIds: [selected],
        context: {
          if (draft?.goal != null) 'goal': draft!.goal,
          if (draft?.experience != null) 'experience': draft!.experience,
          if (draft?.trainingDays != null) 'training_days': draft!.trainingDays,
          if (draft?.sessionMinutes != null)
            'session_minutes': draft!.sessionMinutes,
        },
      );
      if (mounted &&
          requestGeneration == generation &&
          ref.read(authRepositoryProvider).currentUser?.id == id &&
          ref.read(premiumAccessProvider)) {
        setState(() => result = response);
      }
    } on CoachAccessDenied catch (_) {
      if (mounted &&
          requestGeneration == generation &&
          ref.read(authRepositoryProvider).currentUser?.id == id) {
        setState(
          () => error = 'Membership could not be verified, or the daily guidance limit was reached.',
        );
        ref.invalidate(premiumControllerProvider);
      }
    } catch (_) {
      if (mounted &&
          requestGeneration == generation &&
          ref.read(authRepositoryProvider).currentUser?.id == id &&
          ref.read(premiumAccessProvider)) {
        setState(() => result = CoachSuggestion.offline(selected));
      }
    } finally {
      if (mounted && requestGeneration == generation) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      authUserProvider.select((identity) => identity.asData?.value?.id),
      (previous, next) {
        if (previous != next && mounted) {
          setState(() {
            generation++;
            result = null;
            error = null;
            busy = false;
          });
        }
      },
    );
    final premium = ref.watch(premiumAccessProvider);
    final current = result;
    return Scaffold(
      appBar: AppBar(title: const Text('Training guidance')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Suggestions are educational and require your judgment. Choose a manageable weight and speak to a qualified professional about medical concerns.',
          ),
          const SizedBox(height: 16),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(error!),
            ),
          if (!premium) ...[
            const Text(
              'AI guidance requires a verified premium subscription. Free workouts remain available.',
            ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const MembershipScreen(),
                ),
              ),
              child: const Text('Explore premium'),
            ),
          ] else ...[
            DropdownButtonFormField<String>(
              initialValue: action,
              decoration: const InputDecoration(labelText: 'Guidance'),
              items: const [
                DropdownMenuItem(
                  value: 'suggest',
                  child: Text('Training suggestion'),
                ),
                DropdownMenuItem(
                  value: 'explain',
                  child: Text('Explain an exercise'),
                ),
              ],
              onChanged: busy
                  ? null
                  : (value) => setState(() {
                      action = value ?? 'suggest';
                      result = null;
                    }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: exerciseId,
              decoration: const InputDecoration(labelText: 'Exercise'),
              items: [
                for (final exercise in curatedExercises)
                  DropdownMenuItem(
                    value: exercise.id,
                    child: Text(exercise.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: busy
                  ? null
                  : (value) => setState(() {
                      exerciseId = value ?? exerciseId;
                      result = null;
                    }),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: busy ? null : _request,
              child: Text(busy ? 'Checking…' : 'Get guidance'),
            ),
            if (current != null) ...[
              const SizedBox(height: 20),
              Text(
                current.source == 'ai'
                    ? 'AI suggestion'
                    : 'Rules-based guidance',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (current.unavailableReason != null)
                Text(current.unavailableReason!),
              const SizedBox(height: 8),
              Text(current.explanation),
              if (current.sets != null || current.reps != null)
                Text(
                  'Suggested: ${current.sets ?? '—'} sets · ${current.reps ?? '—'} reps',
                ),
              const SizedBox(height: 8),
              const Text('Nothing is added to your plan automatically.'),
            ],
          ],
        ],
      ),
    );
  }
}
