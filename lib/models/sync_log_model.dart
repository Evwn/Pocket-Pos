class SyncLogModel {
  final String id;
  final String entityType;
  final String entityId;
  final String operation;
  final String syncStatus;
  final int attemptCount;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime? syncedAt;

  SyncLogModel({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.syncStatus,
    required this.attemptCount,
    this.errorMessage,
    required this.createdAt,
    this.syncedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'entity_type': entityType,
    'entity_id': entityId,
    'operation': operation,
    'sync_status': syncStatus,
    'attempt_count': attemptCount,
    'error_message': errorMessage,
    'created_at': createdAt.toIso8601String(),
    'synced_at': syncedAt?.toIso8601String(),
  };

  factory SyncLogModel.fromJson(Map<String, dynamic> json) => SyncLogModel(
    id: json['id'] as String,
    entityType: json['entity_type'] as String,
    entityId: json['entity_id'] as String,
    operation: json['operation'] as String,
    syncStatus: json['sync_status'] as String,
    attemptCount: json['attempt_count'] as int,
    errorMessage: json['error_message'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
    syncedAt: json['synced_at'] != null ? DateTime.parse(json['synced_at'] as String) : null,
  );

  SyncLogModel copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? operation,
    String? syncStatus,
    int? attemptCount,
    String? errorMessage,
    DateTime? createdAt,
    DateTime? syncedAt,
  }) => SyncLogModel(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    operation: operation ?? this.operation,
    syncStatus: syncStatus ?? this.syncStatus,
    attemptCount: attemptCount ?? this.attemptCount,
    errorMessage: errorMessage ?? this.errorMessage,
    createdAt: createdAt ?? this.createdAt,
    syncedAt: syncedAt ?? this.syncedAt,
  );
}
