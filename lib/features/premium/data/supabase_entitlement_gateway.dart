import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:liftflow/features/premium/domain/premium_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseEntitlementGateway implements EntitlementGateway {
  const SupabaseEntitlementGateway(this.client);
  final SupabaseClient? client;

  @override
  Future<VerifiedEntitlement> fetch(String userId) async {
    final client = this.client;
    final session = client?.auth.currentSession;
    if (client == null || session == null || session.user.id != userId) {
      throw const PremiumFailure('Connect and sign in to verify membership.');
    }
    final response = await client.functions.invoke(
      'entitlement',
      method: HttpMethod.get,
      headers: {'Authorization': 'Bearer ${session.accessToken}'},
    ).timeout(const Duration(seconds: 12));
    if (client.auth.currentUser?.id != userId || response.status != 200 || response.data is! Map) {
      throw const PremiumFailure('Membership could not be verified. Please retry.');
    }
    return VerifiedEntitlement.fromJson(userId, Map<String, dynamic>.from(response.data as Map));
  }
}

/// Secure device cache only; entries never appear in account exports or sync
/// documents, and are never used past either server expiry or 24 hours.
class SecureEntitlementCache implements EntitlementCache {
  const SecureEntitlementCache({required this.namespace, FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  final String namespace;
  final FlutterSecureStorage _storage;
  String _key(String userId) => 'liftflow.entitlement.$namespace.$userId';

  @override
  Future<VerifiedEntitlement?> read(String userId) async {
    try {
      final raw = await _storage.read(key: _key(userId));
      if (raw == null) return null;
      final json = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      if (json['user_id'] != userId) return null;
      return VerifiedEntitlement.fromJson(userId, json);
    } catch (_) { return null; }
  }

  @override
  Future<void> write(VerifiedEntitlement entitlement) async {
    try {
      await _storage.write(key: _key(entitlement.userId), value: jsonEncode(entitlement.toJson()));
    } catch (_) { /* A secure cache failure never grants offline access. */ }
  }

  @override
  Future<void> remove(String userId) async {
    try { await _storage.delete(key: _key(userId)); } catch (_) { /* Cache remains account-isolated and expires. */ }
  }
}
