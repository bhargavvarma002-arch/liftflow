import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});
  static const questions = <(String, String)>[
    (
      'How do I start a workout?',
      'Open Today and choose a quick workout. Select exercises, then log each set. You can also create a manual routine from My plan.',
    ),
    (
      'Can I train offline?',
      'After signing in and completing onboarding, saved workouts and new sets remain on this device. Changes wait for cloud synchronization when a connection is available.',
    ),
    (
      'How do I recover a workout?',
      'Return to Today and choose Resume Workout. The last saved set and rest timer are restored.',
    ),
    (
      'How do I change a saved set?',
      'Open Progress, choose History, open the workout and tap a saved set. Your progress is recalculated from the saved values.',
    ),
    (
      'What happens when accounts disagree?',
      'Open Cloud synchronization from You. Review the conflict before choosing a version. Export local data first if you need to keep a copy.',
    ),
    (
      'How do I manage a subscription?',
      'Open Membership from You to restore purchases or open the store management page when available. Deleting your account does not cancel a store subscription.',
    ),
    (
      'How can I export or delete my data?',
      'Open You and choose Export data or Delete account. Account deletion requires an online connection and a recent sign-in.',
    ),
    (
      'How do I recover my sign-in?',
      'LiftFlow uses your Google account or, where enabled on iOS, your Apple account. Use that provider to recover access.',
    ),
  ];
  Future<void> _open(BuildContext context, String url) async {
    try {
      if (!await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      )) {
        throw StateError('Unavailable');
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open this link.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Help and privacy')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Frequently asked questions',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          for (final item in questions)
            ExpansionTile(
              title: Text(item.$1),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(item.$2),
                ),
              ],
            ),
          const SizedBox(height: 16),
          if (config.hasLegalConfiguration) ...[
            TextButton(
              onPressed: () => _open(context, config.privacyUrl),
              child: const Text('Privacy policy'),
            ),
            TextButton(
              onPressed: () => _open(context, config.termsUrl),
              child: const Text('Terms of use'),
            ),
          ] else
            const Text(
              'Privacy policy and terms are unavailable until the app owner configures their links.',
            ),
          const SizedBox(height: 12),
          const Text('A support contact has not yet been configured.'),
        ],
      ),
    );
  }
}
