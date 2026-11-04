import 'package:supabase_flutter/supabase_flutter.dart';

class SyncConflict implements Exception {
  const SyncConflict();
}

class StaleSyncSession implements Exception {
  const StaleSyncSession();
}

class RemoteSyncRecord {
  const RemoteSyncRecord({
    required this.kind,
    required this.id,
    required this.payload,
    required this.deleted,
    required this.revision,
    required this.cursor,
  });
  final String kind;
  final String id;
  final Map<String, dynamic> payload;
  final bool deleted;
  final int revision;
  final int cursor;
  factory RemoteSyncRecord.fromJson(Map<String, dynamic> json) =>
      RemoteSyncRecord(
        kind: json['kind'] as String,
        id: json['id'] as String,
        payload: Map<String, dynamic>.from(json['payload'] as Map),
        deleted: json['deleted'] as bool,
        revision: (json['revision'] as num).toInt(),
        cursor: (json['cursor'] as num).toInt(),
      );
}

abstract interface class SyncTransport {
  Future<int> push({
    required String operationId,
    required String kind,
    required String id,
    required int baseRevision,
    required Map<String, dynamic> payload,
    required bool deleted,
  });
  Future<List<RemoteSyncRecord>> pull(int after);
  Future<RemoteSyncRecord> read(String kind, String id);
}

class SupabaseSyncTransport implements SyncTransport {
  const SupabaseSyncTransport(this.client, this.userId);
  final SupabaseClient client;
  final String userId;
  String _token() {
    final session = client.auth.currentSession;
    if (session?.user.id != userId) throw const StaleSyncSession();
    return session!.accessToken;
  }

  void _check() {
    if (client.auth.currentUser?.id != userId) throw const StaleSyncSession();
  }

  @override
  Future<int> push({
    required String operationId,
    required String kind,
    required String id,
    required int baseRevision,
    required Map<String, dynamic> payload,
    required bool deleted,
  }) async {
    final token = _token();
    try {
      final result = await client
          .rpc(
            'apply_sync_operation',
            params: {
              'p_operation_id': operationId,
              'p_kind': kind,
              'p_entity_id': id,
              'p_expected_revision': baseRevision,
              'p_payload': payload,
              'p_deleted': deleted,
            },
          )
          .setHeader('Authorization', 'Bearer $token')
          .timeout(const Duration(seconds: 15));
      _check();
      final revision = ((result as Map)['revision'] as num).toInt();
      if (revision < 1) {
        throw const FormatException('Invalid sync acknowledgement.');
      }
      return revision;
    } on PostgrestException catch (e) {
      if (e.code == '40001') throw const SyncConflict();
      rethrow;
    }
  }

  @override
  Future<List<RemoteSyncRecord>> pull(int after) async {
    final token = _token();
    final result = await client
        .rpc('pull_sync_changes', params: {'p_after': after, 'p_limit': 100})
        .setHeader('Authorization', 'Bearer $token')
        .timeout(const Duration(seconds: 15));
    _check();
    return [
      for (final row in result as List)
        RemoteSyncRecord.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  @override
  Future<RemoteSyncRecord> read(String kind, String id) async {
    final token = _token();
    final result = await client
        .from('sync_records')
        .select('kind,id,payload,deleted,revision,cursor')
        .eq('user_id', userId)
        .eq('kind', kind)
        .eq('id', id)
        .single()
        .setHeader('Authorization', 'Bearer $token')
        .timeout(const Duration(seconds: 15));
    _check();
    return RemoteSyncRecord.fromJson(result);
  }
}
