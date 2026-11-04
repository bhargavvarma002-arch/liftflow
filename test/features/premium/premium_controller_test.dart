import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/premium/application/premium_controller.dart';
import 'package:liftflow/features/premium/domain/premium_models.dart';

void main() {
  final now = DateTime.utc(2026, 10, 31, 12);
  late _Billing billing;
  late _Server server;
  late _Cache cache;
  late _Auth auth;
  late ProviderContainer container;
  setUp(() {
    billing = _Billing();
    server = _Server();
    cache = _Cache();
    auth = _Auth();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        authUserProvider.overrideWith((ref) => Stream.value(auth.currentUser)),
        billingGatewayProvider.overrideWithValue(billing),
        entitlementGatewayProvider.overrideWithValue(server),
        entitlementCacheProvider.overrideWithValue(cache),
        premiumClockProvider.overrideWithValue(() => now),
      ],
    );
    final authSubscription = container.listen(authUserProvider, (_, _) {});
    final premiumSubscription = container.listen(
      premiumControllerProvider,
      (_, _) {},
    );
    addTearDown(authSubscription.close);
    addTearDown(premiumSubscription.close);
    addTearDown(container.dispose);
  });
  Future<void> start() async {
    await container
        .read(authUserProvider.future)
        .timeout(const Duration(seconds: 5));
    await container
        .read(premiumControllerProvider.future)
        .timeout(const Duration(seconds: 5));
  }

  VerifiedEntitlement active({
    DateTime? expiry,
    DateTime? verified,
    String userId = 'account-a',
  }) => VerifiedEntitlement(
    userId: userId,
    active: true,
    verifiedAt: verified ?? now.subtract(const Duration(minutes: 2)),
    expiresAt: expiry ?? now.add(const Duration(days: 1)),
  );
  test(
    'store success alone does not unlock access without backend verification',
    () async {
      await start();
      expect(container.read(premiumAccessProvider), isFalse);
      await container
          .read(premiumControllerProvider.notifier)
          .purchase('monthly');
      expect(billing.purchases, 1);
      expect(container.read(premiumAccessProvider), isFalse);
      expect(
        container.read(premiumControllerProvider).requireValue.error,
        contains('could not be verified'),
      );
    },
  );
  test('restore unlocks only after backend verifies the same user', () async {
    await start();
    server.value = active();
    await container.read(premiumControllerProvider.notifier).restore();
    expect(container.read(premiumAccessProvider), isTrue);
    expect(cache.value?.userId, 'account-a');
  });
  test(
    'cancelled purchase never grants access or calls the backend again',
    () async {
      billing.outcome = PurchaseOutcome.cancelled;
      await start();
      final calls = server.calls;
      await container
          .read(premiumControllerProvider.notifier)
          .purchase('monthly');
      expect(container.read(premiumAccessProvider), isFalse);
      expect(server.calls, calls);
      expect(
        container.read(premiumControllerProvider).requireValue.message,
        'Purchase cancelled.',
      );
    },
  );
  test(
    'expired and other-account caches cannot grant access offline',
    () async {
      cache.value = active(expiry: now.subtract(const Duration(seconds: 1)));
      await start();
      expect(container.read(premiumAccessProvider), isFalse);
      cache.value = active(userId: 'account-b');
      container.invalidate(premiumControllerProvider);
      await container.read(premiumControllerProvider.future);
      expect(container.read(premiumAccessProvider), isFalse);
      expect(
        active(verified: now.subtract(const Duration(hours: 25)))
            .permitsAccess(now),
        isFalse,
      );
    },
  );
  test(
    'active access is invalidated when the verified entitlement expires',
    () async {
      final realNow = DateTime.now().toUtc();
      final verified = VerifiedEntitlement(
        userId: 'account-a',
        active: true,
        verifiedAt: realNow.subtract(const Duration(minutes: 1)),
        expiresAt: realNow.add(const Duration(seconds: 1)),
      );
      final liveServer = _Server()..value = verified;
      final liveContainer = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          authUserProvider.overrideWith(
            (ref) => Stream.value(auth.currentUser),
          ),
          billingGatewayProvider.overrideWithValue(_Billing()),
          entitlementGatewayProvider.overrideWithValue(liveServer),
          entitlementCacheProvider.overrideWithValue(_Cache()),
          premiumClockProvider.overrideWithValue(() => DateTime.now().toUtc()),
        ],
      );
      addTearDown(liveContainer.dispose);
      final authSub = liveContainer.listen(authUserProvider, (_, _) {});
      final premiumSub = liveContainer.listen(
        premiumControllerProvider,
        (_, _) {},
      );
      final accessSub = liveContainer.listen(premiumAccessProvider, (_, _) {});
      addTearDown(authSub.close);
      addTearDown(premiumSub.close);
      addTearDown(accessSub.close);
      await liveContainer.read(authUserProvider.future);
      await liveContainer.read(premiumControllerProvider.future);
      expect(liveContainer.read(premiumAccessProvider), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(liveContainer.read(premiumAccessProvider), isFalse);
    },
  );
  test('a fresh device cache alone cannot grant premium access', () async {
    cache.value = active();
    await start();
    expect(
      container.read(premiumControllerProvider).requireValue.offline,
      isTrue,
    );
    expect(container.read(premiumAccessProvider), isFalse);
  });
  test(
    'late verification for a previous account cannot replace the new account',
    () async {
      final changes = StreamController<AuthUser?>.broadcast();
      final switching = _SwitchingAuth();
      final slow = _SwitchingServer(now);
      final secondContainer = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(switching),
          authUserProvider.overrideWith((ref) => changes.stream),
          billingGatewayProvider.overrideWithValue(_Billing()),
          entitlementGatewayProvider.overrideWithValue(slow),
          entitlementCacheProvider.overrideWithValue(_Cache()),
          premiumClockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(() async {
        secondContainer.dispose();
        await changes.close();
      });
      final authSub = secondContainer.listen(authUserProvider, (_, _) {});
      final premiumSub = secondContainer.listen(
        premiumControllerProvider,
        (_, _) {},
      );
      addTearDown(authSub.close);
      addTearDown(premiumSub.close);
      changes.add(switching.user);
      await slow.started.future.timeout(const Duration(seconds: 5));
      switching.user = const AuthUser(id: 'account-b');
      changes.add(switching.user);
      for (
        var i = 0;
        i < 20 &&
            secondContainer
                    .read(premiumControllerProvider)
                    .asData
                    ?.value
                    .userId !=
                'account-b';
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(
        secondContainer.read(premiumControllerProvider).asData?.value.userId,
        'account-b',
      );
      slow.release.complete(active());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(
        secondContainer.read(premiumControllerProvider).asData?.value.userId,
        'account-b',
      );
      expect(secondContainer.read(premiumAccessProvider), isFalse);
    },
  );
}

class _Auth extends UnconfiguredAuthRepository {
  @override
  AuthUser? get currentUser => const AuthUser(id: 'account-a');
  @override
  bool get isConfigured => true;
}

class _Billing implements BillingGateway {
  int purchases = 0;
  PurchaseOutcome outcome = PurchaseOutcome.completed;
  @override
  bool get isConfigured => true;
  @override
  Future<void> bindUser(String? id) async {}
  @override
  Future<List<MembershipProduct>> products(String id) async => [
    const MembershipProduct(
      id: 'monthly',
      title: 'Monthly',
      description: 'Store plan',
      price: '£1',
      period: 'month',
    ),
  ];
  @override
  Future<PurchaseOutcome> purchase(String id, String productId) async {
    purchases++;
    return outcome;
  }

  @override
  Future<void> restore(String id) async {}
  @override
  Future<Uri?> managementUrl(String id) async => null;
}

class _Server implements EntitlementGateway {
  VerifiedEntitlement? value;
  int calls = 0;
  @override
  Future<VerifiedEntitlement> fetch(String userId) async {
    calls++;
    if (value == null) throw const PremiumFailure('Offline');
    return value!;
  }
}

class _Cache implements EntitlementCache {
  VerifiedEntitlement? value;
  @override
  Future<VerifiedEntitlement?> read(String id) async => value;
  @override
  Future<void> write(VerifiedEntitlement entitlement) async {
    value = entitlement;
  }

  @override
  Future<void> remove(String id) async {
    value = null;
  }
}

class _SwitchingAuth extends UnconfiguredAuthRepository {
  AuthUser user = const AuthUser(id: 'account-a');
  @override
  AuthUser? get currentUser => user;
  @override
  bool get isConfigured => true;
}

class _SwitchingServer implements EntitlementGateway {
  _SwitchingServer(this.now);
  final DateTime now;
  final started = Completer<void>();
  final release = Completer<VerifiedEntitlement>();
  @override
  Future<VerifiedEntitlement> fetch(String userId) {
    if (userId == 'account-a') {
      if (!started.isCompleted) started.complete();
      return release.future;
    }
    return Future.value(
      VerifiedEntitlement(
        userId: userId,
        active: false,
        verifiedAt: now,
        expiresAt: null,
      ),
    );
  }
}
