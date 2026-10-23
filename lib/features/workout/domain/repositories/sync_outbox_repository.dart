enum SyncOperationStatus { pending, inFlight, failed, synced }

class SyncOutboxOperation {
  const SyncOutboxOperation({
    required this.operationId,
    required this.entityType,
    required this.entityId,
    required this.entityRevision,
    required this.operationKind,
    required this.payloadJson,
    required this.status,
    required this.retryCount,
    required this.createdAt,
    required this.updatedAt,
    this.nextAttemptAt,
    this.lastAttemptAt,
    this.lastError,
  });

  final String operationId;
  final String entityType;
  final String entityId;
  final int entityRevision;
  final String operationKind;
  final String payloadJson;
  final SyncOperationStatus status;
  final int retryCount;
  final DateTime? nextAttemptAt;
  final DateTime? lastAttemptAt;
  final String? lastError;
  final DateTime createdAt;
  final DateTime updatedAt;
}

abstract interface class SyncOutboxRepository {
  Future<List<SyncOutboxOperation>> pendingOperations({int limit = 100});

  Future<void> markAttemptFailed({
    required String operationId,
    required String error,
    required DateTime nextAttemptAt,
  });

  Future<void> markSynced(String operationId);
}
