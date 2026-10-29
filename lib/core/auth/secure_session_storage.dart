import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Native session credentials stay in the platform credential store.
/// Web persistence has browser security limits; it is not a server secret vault.
class SecureSessionStorage extends LocalStorage {
  SecureSessionStorage({
    required this.projectHost,
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage();

  final String projectHost;
  final FlutterSecureStorage _storage;
  String get _key => 'liftflow.auth.$projectHost';

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async => await accessToken() != null;

  @override
  Future<String?> accessToken() => _storage.read(key: _key);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: _key, value: persistSessionString);

  @override
  Future<void> removePersistedSession() => _storage.delete(key: _key);
}
