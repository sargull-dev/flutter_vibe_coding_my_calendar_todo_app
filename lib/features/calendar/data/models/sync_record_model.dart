import 'package:equatable/equatable.dart';

enum SyncOperation { create, update, delete }

enum SyncEntityType { event, task }

class SyncRecordModel extends Equatable {
  final String id;
  final String entityId;
  final SyncEntityType entityType;
  final SyncOperation operation;
  final DateTime createdAt;
  final int retryCount;

  const SyncRecordModel({
    required this.id,
    required this.entityId,
    required this.entityType,
    required this.operation,
    required this.createdAt,
    this.retryCount = 0,
  });

  factory SyncRecordModel.fromJson(Map<String, dynamic> json) {
    return SyncRecordModel(
      id: json['id'] as String,
      entityId: json['entity_id'] as String,
      entityType: SyncEntityType.values.firstWhere(
        (e) => e.name == json['entity_type'],
      ),
      operation: SyncOperation.values.firstWhere(
        (e) => e.name == json['operation'],
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      retryCount: json['retry_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'entity_id': entityId,
      'entity_type': entityType.name,
      'operation': operation.name,
      'created_at': createdAt.toIso8601String(),
      'retry_count': retryCount,
    };
  }

  SyncRecordModel copyWith({
    String? id,
    String? entityId,
    SyncEntityType? entityType,
    SyncOperation? operation,
    DateTime? createdAt,
    int? retryCount,
  }) {
    return SyncRecordModel(
      id: id ?? this.id,
      entityId: entityId ?? this.entityId,
      entityType: entityType ?? this.entityType,
      operation: operation ?? this.operation,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    entityId,
    entityType,
    operation,
    createdAt,
    retryCount,
  ];
}
