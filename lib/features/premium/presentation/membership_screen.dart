import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/features/premium/application/premium_controller.dart';
import 'package:url_launcher/url_launcher.dart';

class MembershipScreen extends ConsumerWidget {
  const MembershipScreen({super.key});
  Future<void> _open(BuildContext context, Uri? uri) async {
    try {
      if (uri == null ||
          uri.scheme != 'https' ||
          !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw StateError('Link unavailable');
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
      appBar: AppBar(title: const Text('Membership')),
      body: ref
          .watch(premiumControllerProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: TextButton(
                onPressed: () => ref.invalidate(premiumControllerProvider),
                child: const Text('Could not load membership. Retry'),
              ),
            ),
            data: (state) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  ref.watch(premiumAccessProvider)
                      ? 'Premium verified'
                      : 'Free membership',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Free training includes workouts, your exercise library, history and local data export. Premium features require a verified subscription.',
                ),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(state.error!),
                  ),
                if (state.message != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(state.message!),
                  ),
                if (!state.storeAvailable)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Text(
                      'Subscriptions are not available until the store is configured.',
                    ),
                  ),
                if (state.storeAvailable && state.products.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Text(
                      'No subscription products are currently available.',
                    ),
                  ),
                for (final product in state.products)
                  Card(
                    child: ListTile(
                      title: Text(product.title),
                      subtitle: Text(
                        '${product.price} / ${product.period}\n${product.description}',
                      ),
                      isThreeLine: true,
                      trailing: FilledButton(
                        onPressed: state.busy
                            ? null
                            : () => ref
                                  .read(premiumControllerProvider.notifier)
                                  .purchase(product.id),
                        child: const Text('Subscribe'),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: !state.storeAvailable || state.busy
                      ? null
                      : () => ref
                            .read(premiumControllerProvider.notifier)
                            .restore(),
                  child: const Text('Restore purchases'),
                ),
                TextButton(
                  onPressed: !state.storeAvailable || state.busy
                      ? null
                      : () async {
                          final url = await ref
                              .read(premiumControllerProvider.notifier)
                              .managementUrl();
                          if (context.mounted) await _open(context, url);
                        },
                  child: const Text('Manage subscription'),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(premiumControllerProvider),
                  child: const Text('Refresh membership'),
                ),
                const Text(
                  'Subscriptions renew under the terms shown by your store. You can manage or cancel in the store settings.',
                ),
                Wrap(
                  spacing: 16,
                  children: [
                    TextButton(
                      onPressed: config.hasLegalConfiguration
                          ? () =>
                                _open(context, Uri.tryParse(config.privacyUrl))
                          : null,
                      child: const Text('Privacy policy'),
                    ),
                    TextButton(
                      onPressed: config.hasLegalConfiguration
                          ? () => _open(context, Uri.tryParse(config.termsUrl))
                          : null,
                      child: const Text('Terms of use'),
                    ),
                  ],
                ),
              ],
            ),
          ),
    );
  }
}
