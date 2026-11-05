enum PurchaseOutcome { completed, cancelled, pending }

class MembershipProduct {
  const MembershipProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.period,
  });

  final String id;
  final String title;
  final String description;
  final String price;
  final String period;
}

/// A snapshot obtained from the authenticated backend, never from a purchase
/// button, editable preferences, or the device SDK's local premium boolean.
class VerifiedEntitlement {
  const VerifiedEntitlement({
    required this.userId,
    required this.active,
    required this.verifiedAt,
    required this.expiresAt,
  });

  final String userId;
  final bool active;
  final DateTime verifiedAt;
  final DateTime? expiresAt;

  bool permitsAccess(DateTime now) =>
      active &&
      expiresAt != null &&
      now.isBefore(expiresAt!) &&
      !now.isBefore(verifiedAt) &&
      now.difference(verifiedAt) < const Duration(hours: 24);

  factory VerifiedEntitlement.fromJson(
    String userId,
    Map<String, dynamic> json,
  ) {
    final verified = DateTime.tryParse(json['verified_at']?.toString() ?? '');
    final expires = DateTime.tryParse(json['expires_at']?.toString() ?? '');
    if (verified == null || json['active'] is! bool ||
        json['source'] != 'revenuecat') {
      throw const PremiumFailure('Membership could not be verified. Retry when connected.');
    }
    return VerifiedEntitlement(
      userId: userId,
      active: json['active'] == true && expires != null,
      verifiedAt: verified.toUtc(),
      expiresAt: expires?.toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'active': active,
    'verified_at': verifiedAt.toIso8601String(),
    'expires_at': expiresAt?.toIso8601String(),
    'source': 'revenuecat',
  };
}

class PremiumFailure implements Exception {
  const PremiumFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract interface class BillingGateway {
  bool get isConfigured;
  Future<void> bindUser(String? userId);
  Future<List<MembershipProduct>> products(String userId);
  Future<PurchaseOutcome> purchase(String userId, String productId);
  Future<void> restore(String userId);
  Future<Uri?> managementUrl(String userId);
}

abstract interface class EntitlementGateway {
  Future<VerifiedEntitlement> fetch(String userId);
}

abstract interface class EntitlementCache {
  Future<VerifiedEntitlement?> read(String userId);
  Future<void> write(VerifiedEntitlement entitlement);
  Future<void> remove(String userId);
}

class PremiumState {
  const PremiumState({
    this.userId,
    this.entitlement,
    this.products = const [],
    this.storeAvailable = false,
    this.busy = false,
    this.offline = false,
    this.message,
    this.error,
  });

  final String? userId;
  final VerifiedEntitlement? entitlement;
  final List<MembershipProduct> products;
  final bool storeAvailable;
  final bool busy;
  final bool offline;
  final String? message;
  final String? error;

  PremiumState copyWith({
    VerifiedEntitlement? entitlement,
    bool? busy,
    bool? offline,
    String? message,
    String? error,
  }) => PremiumState(
    userId: userId,
    entitlement: entitlement ?? this.entitlement,
    products: products,
    storeAvailable: storeAvailable,
    busy: busy ?? this.busy,
    offline: offline ?? this.offline,
    message: message,
    error: error,
  );
}
