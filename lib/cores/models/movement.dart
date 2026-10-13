import 'package:equatable/equatable.dart';
import 'package:mepov/cores/helpers/app_texts.dart';

// ─────────────────────────────────────────────
//  MOVEMENT TYPE
// ─────────────────────────────────────────────

enum MovementType {
  stockIn,
  stockOut,
  adjustment;

  /// Libellé affiché.
  String get label => switch (this) {
    MovementType.stockIn => AppTexts.movementStockIn,
    MovementType.stockOut => AppTexts.movementStockOut,
    MovementType.adjustment => AppTexts.movementAdjustment,
  };

  static MovementType fromDb(String value) => switch (value) {
    'stock_in' => MovementType.stockIn,
    'stock_out' => MovementType.stockOut,
    'adjustment' => MovementType.adjustment,
    _ => throw ArgumentError('MovementType inconnue : $value'),
  };

  String toDb() => switch (this) {
    MovementType.stockIn => 'stock_in',
    MovementType.stockOut => 'stock_out',
    MovementType.adjustment => 'adjustment',
  };
}

// ─────────────────────────────────────────────
//  MOVEMENT SOURCE
// ─────────────────────────────────────────────

/// Origine d'un mouvement : saisi à la main, ou créé par une vente, un remboursement, un transfert.
enum MovementSource {
  manual,
  sale,
  refund,
  transfer,

  /// Valeur lue en base mais inconnue de cette version ; jamais écrite.
  unknown;

  static MovementSource fromDb(String? value) => switch (value) {
    null || 'manual' => MovementSource.manual,
    'sale' => MovementSource.sale,
    'refund' => MovementSource.refund,
    'transfer' => MovementSource.transfer,
    _ => MovementSource.unknown,
  };

  String toDb() => name;
}

// ─────────────────────────────────────────────
//  MOVEMENT
// ─────────────────────────────────────────────

class Movement extends Equatable {
  const Movement({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.createdAt,
    this.origin,
    this.destination,
    this.reason,
    this.source = MovementSource.manual,
  });

  final String id;
  final String productId;
  final MovementType type;

  /// Toujours positif. Le sens est donné par [type].
  final int quantity;

  final String? origin;
  final String? destination;
  final String? reason;
  final DateTime createdAt;
  final MovementSource source;

  /// Seuls les mouvements saisis à la main sont modifiables ; les autres suivent leur vente,
  /// leur remboursement ou leur transfert.
  bool get isManual => source == MovementSource.manual;

  Map<String, dynamic> toMap() => {
    'product_id': productId,
    'type': type.toDb(),
    'quantity': quantity,
    'origin': origin,
    'destination': destination,
    'reason': reason,
    'created_at': createdAt.toIso8601String(),
    'source': source.toDb(),
  };

  factory Movement.fromMap(Map<String, dynamic> map) => Movement(
    id: map['id'] as String,
    productId: map['product_id'] as String,
    type: MovementType.fromDb(map['type'] as String),
    quantity: map['quantity'] as int,
    origin: map['origin'] as String?,
    destination: map['destination'] as String?,
    reason: map['reason'] as String?,
    createdAt: DateTime.parse(map['created_at'] as String),
    source: MovementSource.fromDb(map['source'] as String?),
  );

  Movement copyWith({
    String? id,
    String? productId,
    MovementType? type,
    int? quantity,
    String? origin,
    String? destination,
    String? reason,
    DateTime? createdAt,
    MovementSource? source,
  }) => Movement(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    type: type ?? this.type,
    quantity: quantity ?? this.quantity,
    origin: origin ?? this.origin,
    destination: destination ?? this.destination,
    reason: reason ?? this.reason,
    createdAt: createdAt ?? this.createdAt,
    source: source ?? this.source,
  );

  @override
  List<Object?> get props => [id, productId, type, quantity, origin, destination, reason, createdAt, source];
}
