import 'dart:convert';

enum SyncEntity {
  product,
  expense,
  sale,
  movement,
  payment;

  static SyncEntity fromDb(String v) => switch (v) {
    'product'  => SyncEntity.product,
    'expense'  => SyncEntity.expense,
    'sale'     => SyncEntity.sale,
    'movement' => SyncEntity.movement,
    'payment'  => SyncEntity.payment,
    _          => throw ArgumentError('SyncEntity inconnue : $v'),
  };

  String toDb() => name;
}

enum SyncOperation {
  create,
  update,
  delete;

  static SyncOperation fromDb(String v) => switch (v) {
    'create' => SyncOperation.create,
    'update' => SyncOperation.update,
    'delete' => SyncOperation.delete,
    _        => throw ArgumentError('SyncOperation inconnue : $v'),
  };

  String toDb() => name;
}

class SyncQueueEntry {
  const SyncQueueEntry({
    this.id,
    required this.entity,
    required this.operation,
    required this.payload,
    required this.createdAt,
    this.retryCount = 0,
  });

  final int? id;
  final SyncEntity entity;
  final SyncOperation operation;

  /// Données sérialisées en JSON (DTO ou {id} pour les suppressions).
  final Map<String, dynamic> payload;

  final DateTime createdAt;

  /// Nombre de tentatives de sync échouées.
  final int retryCount;

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'entity':      entity.toDb(),
    'operation':   operation.toDb(),
    'payload':     jsonEncode(payload),
    'created_at':  createdAt.toIso8601String(),
    'retry_count': retryCount,
  };

  factory SyncQueueEntry.fromMap(Map<String, dynamic> map) => SyncQueueEntry(
    id:          map['id'] as int?,
    entity:      SyncEntity.fromDb(map['entity'] as String),
    operation:   SyncOperation.fromDb(map['operation'] as String),
    payload:     jsonDecode(map['payload'] as String) as Map<String, dynamic>,
    createdAt:   DateTime.parse(map['created_at'] as String),
    retryCount:  map['retry_count'] as int? ?? 0,
  );
}
