import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/premium/data/revenuecat_billing_gateway.dart';
import 'package:liftflow/features/premium/data/supabase_entitlement_gateway.dart';
import 'package:liftflow/features/premium/domain/premium_models.dart';

final billingGatewayProvider = Provider<BillingGateway>(
  (ref) => RevenueCatBillingGateway(),
);
final entitlementGatewayProvider = Provider<EntitlementGateway>(
  (ref) => SupabaseEntitlementGateway(ref.watch(supabaseClientProvider)),
);
final entitlementCacheProvider = Provider<EntitlementCache>((ref) {
  final url = ref.watch(appConfigProvider).supabaseUrl;
  return SecureEntitlementCache(
    namespace: Uri.tryParse(url)?.host ?? 'unconfigured',
  );
});
final premiumClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);
final premiumControllerProvider =
    AsyncNotifierProvider<PremiumController, PremiumState>(
      PremiumController.new,
    );
final premiumAccessProvider = Provider<bool>((ref) {
  final state = ref.watch(premiumControllerProvider).asData?.value;
  final id = ref.watch(authUserProvider).asData?.value?.id;
  final entitlement = state?.entitlement;
  final now = ref.watch(premiumClockProvider)();
  final permitted =
      id != null &&
      state?.userId == id &&
      state?.offline == false &&
      entitlement?.userId == id &&
      (entitlement?.permitsAccess(now) ?? false);
  if (permitted) {
    final verifiedDeadline = entitlement!.verifiedAt.add(
      const Duration(hours: 24),
    );
    final expires = entitlement.expiresAt!;
    final deadline = expires.isBefore(verifiedDeadline)
        ? expires
        : verifiedDeadline;
    final timer = Timer(deadline.difference(now), ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }
  return permitted;
});

class PremiumController extends AsyncNotifier<PremiumState> {
  int _generation = 0;
  bool _current(String id, int generation) =>
      ref.mounted &&
      _generation == generation &&
      ref.read(authRepositoryProvider).currentUser?.id == id;
  @override
  Future<PremiumState> build() async {
    final id = ref.watch(
      authUserProvider.select((identity) => identity.asData?.value?.id),
    );
    final billing = ref.watch(billingGatewayProvider);
    final gateway = ref.watch(entitlementGatewayProvider);
    final cache = ref.watch(entitlementCacheProvider);
    final generation = ++_generation;
    if (id == null) {
      await billing.bindUser(null);
      return const PremiumState();
    }
    var storeAvailable = false;
    List<MembershipProduct> products = const [];
    try {
      await billing.bindUser(id);
      if (!_current(id, generation)) return const PremiumState();
      if (billing.isConfigured) {
        products = await billing.products(id);
        storeAvailable = true;
      }
    } catch (_) {
      /* Free training still works when the store is unavailable. */
    }
    if (!_current(id, generation)) return const PremiumState();
    try {
      final entitlement = await gateway.fetch(id);
      if (!_current(id, generation) || entitlement.userId != id) {
        return const PremiumState();
      }
      await cache.write(entitlement);
      if (!_current(id, generation)) return const PremiumState();
      return PremiumState(
        userId: id,
        entitlement: entitlement,
        products: products,
        storeAvailable: storeAvailable,
      );
    } catch (_) {
      final saved = await cache.read(id);
      if (!_current(id, generation)) return const PremiumState();
      final usable =
          saved != null &&
          saved.userId == id &&
          saved.permitsAccess(ref.read(premiumClockProvider)());
      return PremiumState(
        userId: id,
        entitlement: usable ? saved : null,
        products: products,
        storeAvailable: storeAvailable,
        offline: true,
        error: 'Membership could not be verified. Connect and try again.',
      );
    }
  }

  Future<void> purchase(String productId) =>
      _perform((billing, id) => billing.purchase(id, productId));
  Future<void> restore() => _perform((billing, id) async {
    await billing.restore(id);
    return PurchaseOutcome.completed;
  });

  Future<void> _perform(
    Future<PurchaseOutcome> Function(BillingGateway, String) action,
  ) async {
    final previous = state.asData?.value;
    final id = previous?.userId;
    if (id == null ||
        previous == null ||
        previous.busy ||
        !previous.storeAvailable ||
        !_current(id, _generation)) {
      return;
    }
    final generation = _generation;
    final billing = ref.read(billingGatewayProvider);
    final gateway = ref.read(entitlementGatewayProvider);
    final cache = ref.read(entitlementCacheProvider);
    state = AsyncData(previous.copyWith(busy: true));
    try {
      final outcome = await action(billing, id);
      if (!_current(id, generation)) return;
      if (outcome == PurchaseOutcome.cancelled ||
          outcome == PurchaseOutcome.pending) {
        state = AsyncData(
          previous.copyWith(
            message: outcome == PurchaseOutcome.cancelled
                ? 'Purchase cancelled.'
                : 'Payment is pending store confirmation.',
          ),
        );
        return;
      }
      // Store callbacks alone never grant access. Re-fetch the trusted server.
      final entitlement = await gateway.fetch(id);
      if (!_current(id, generation) || entitlement.userId != id) return;
      await cache.write(entitlement);
      if (!_current(id, generation)) return;
      state = AsyncData(
        previous.copyWith(
          entitlement: entitlement,
          offline: false,
          message: entitlement.permitsAccess(ref.read(premiumClockProvider)())
              ? 'Membership verified.'
              : 'The store has not confirmed an active membership.',
        ),
      );
    } catch (_) {
      if (_current(id, generation)) {
        state = AsyncData(
          previous.copyWith(
            error: 'Membership could not be verified. Please retry.',
          ),
        );
      }
    }
  }

  Future<Uri?> managementUrl() async {
    final id = state.asData?.value.userId;
    if (id == null || !_current(id, _generation)) return null;
    try {
      final result = await ref.read(billingGatewayProvider).managementUrl(id);
      return _current(id, _generation) ? result : null;
    } catch (_) {
      return null;
    }
  }
}
