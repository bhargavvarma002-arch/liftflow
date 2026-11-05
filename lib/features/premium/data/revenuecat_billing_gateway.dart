import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:liftflow/features/premium/domain/premium_models.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Store SDK calls, including account changes, share one serial queue. A store
/// sheet opened for account A can never be silently rebound to account B.
class RevenueCatBillingGateway implements BillingGateway {
  RevenueCatBillingGateway({String? publicKey})
    : _publicKey = publicKey ?? _platformKey();

  final String _publicKey;
  Future<void> _queue = Future.value();
  final Map<String, Package> _packages = {};
  String? _userId;

  static String _platformKey() {
    if (kIsWeb) return '';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => const String.fromEnvironment(
        'REVENUECAT_ANDROID_PUBLIC_KEY',
      ),
      TargetPlatform.iOS => const String.fromEnvironment(
        'REVENUECAT_IOS_PUBLIC_KEY',
      ),
      _ => '',
    };
  }

  @override
  bool get isConfigured =>
      _publicKey.startsWith('goog_') || _publicKey.startsWith('appl_');

  Future<T> _serial<T>(Future<T> Function() action) {
    final task = _queue.then((_) => action());
    _queue = task.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return task;
  }

  Future<void> _checkUser(String userId) async {
    if (!isConfigured ||
        _userId != userId ||
        !await Purchases.isConfigured ||
        await Purchases.appUserID != userId) {
      throw const PremiumFailure(
        'Your account changed. Reopen membership before continuing.',
      );
    }
  }

  @override
  Future<void> bindUser(String? userId) => _serial(() async {
    if (!isConfigured) return;
    _packages.clear();
    if (userId == null) {
      _userId = null;
      if (await Purchases.isConfigured && !await Purchases.isAnonymous) {
        await Purchases.logOut();
      }
      return;
    }
    if (!await Purchases.isConfigured) {
      await Purchases.setLogLevel(LogLevel.error);
      await Purchases.configure(
        PurchasesConfiguration(_publicKey)..appUserID = userId,
      );
    } else if (await Purchases.appUserID != userId) {
      await Purchases.logIn(userId);
    }
    _userId = userId;
  });

  @override
  Future<List<MembershipProduct>> products(String userId) => _serial(() async {
    await _checkUser(userId);
    final offering = (await Purchases.getOfferings()).current;
    await _checkUser(userId);
    _packages.clear();
    final result = <MembershipProduct>[];
    for (final package in offering?.availablePackages ?? <Package>[]) {
      final product = package.storeProduct;
      if (product.subscriptionPeriod == null) continue;
      _packages[package.identifier] = package;
      result.add(
        MembershipProduct(
          id: package.identifier,
          title: product.title,
          description: product.description,
          price: product.priceString,
          period: describeSubscriptionPeriod(product.subscriptionPeriod!),
        ),
      );
    }
    return result;
  });

  @override
  Future<PurchaseOutcome> purchase(String userId, String productId) =>
      _serial(() async {
        await _checkUser(userId);
        final package = _packages[productId];
        if (package == null) {
          throw const PremiumFailure(
            'This subscription is no longer available. Refresh membership.',
          );
        }
        try {
          await Purchases.purchase(PurchaseParams.package(package));
          await _checkUser(userId);
          return PurchaseOutcome.completed;
        } on PlatformException catch (error) {
          final code = PurchasesErrorHelper.getErrorCode(error);
          if (code == PurchasesErrorCode.purchaseCancelledError) {
            return PurchaseOutcome.cancelled;
          }
          if (code == PurchasesErrorCode.paymentPendingError) {
            return PurchaseOutcome.pending;
          }
          throw const PremiumFailure(
            'The store could not complete this purchase. Please try again.',
          );
        }
      });

  @override
  Future<void> restore(String userId) => _serial(() async {
    await _checkUser(userId);
    await Purchases.restorePurchases();
    await _checkUser(userId);
  });

  @override
  Future<Uri?> managementUrl(String userId) => _serial(() async {
    await _checkUser(userId);
    final value = (await Purchases.getCustomerInfo()).managementURL;
    await _checkUser(userId);
    final uri = Uri.tryParse(value ?? '');
    if (uri?.scheme == 'https' &&
        const {'apps.apple.com', 'play.google.com'}.contains(uri?.host)) {
      return uri;
    }
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => Uri.parse(
        'https://apps.apple.com/account/subscriptions',
      ),
      TargetPlatform.android => Uri.parse(
        'https://play.google.com/store/account/subscriptions',
      ),
      _ => null,
    };
  });
}

String describeSubscriptionPeriod(String value) {
  final match = RegExp(r'^P([1-9][0-9]*)(D|W|M|Y)$').firstMatch(value);
  if (match == null) return 'billing period shown by the store';
  final number = int.parse(match.group(1)!);
  final unit = switch (match.group(2)) {
    'D' => 'day',
    'W' => 'week',
    'M' => 'month',
    _ => 'year',
  };
  return number == 1 ? unit : '$number ${unit}s';
}
