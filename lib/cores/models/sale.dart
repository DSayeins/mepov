import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale_item.dart';

// ─────────────────────────────────────────────
//  SALE TYPE
// ─────────────────────────────────────────────

enum SaleType {
  sale,
  credit,
  refund;

  static SaleType fromDb(String value) => switch (value) {
    'sale' => SaleType.sale,
    'credit' => SaleType.credit,
    'refund' => SaleType.refund,
    _ => throw ArgumentError('SaleType inconnue : $value'),
  };

  String toDb() => switch (this) {
    SaleType.sale => 'sale',
    SaleType.credit => 'credit',
    SaleType.refund => 'refund',
  };
}

// ─────────────────────────────────────────────
//  SALE STATUS
// ─────────────────────────────────────────────

enum SaleStatus {
  completed,
  deferred;

  static SaleStatus fromDb(String value) => switch (value) {
    'completed' => SaleStatus.completed,
    'deferred' => SaleStatus.deferred,
    _ => throw ArgumentError('SaleStatus inconnue : $value'),
  };

  String toDb() => switch (this) {
    SaleStatus.completed => 'completed',
    SaleStatus.deferred => 'deferred',
  };
}

// ─────────────────────────────────────────────
//  SALE
// ─────────────────────────────────────────────

class Sale extends Equatable {
  const Sale({
    required this.id,
    required this.type,
    required this.status,
    required this.total,
    required this.createdAt,
    this.paymentMethod,
    this.clientId,
    this.client,
    this.payments,
    this.items,
    this.expenses,
    this.userId,
    this.userName,
    this.discount = 0,
  });

  final String id;

  /// Nature de la vente : caisse ou crédit.
  final SaleType type;

  /// État du règlement : completed (soldé) ou deferred (en attente).
  final SaleStatus status;

  final int total;
  final DateTime createdAt;
  final PaymentMethod? paymentMethod;

  /// Requis si [type] == [SaleType.credit].
  final String? clientId;

  /// Client associé — null si non encore chargé.
  final Client? client;

  /// Paiements associés — null si non encore chargés.
  final List<Payment>? payments;

  /// Lignes de vente — null si non encore chargées.
  final List<SaleItem>? items;

  /// Dépenses liées (remboursements) — null si non encore chargées.
  final List<Expense>? expenses;

  /// Utilisateur qui a enregistré la vente ; null pour les ventes antérieures à la migration v16.
  final String? userId;
  final String? userName;

  /// Remise globale (montant), déjà déduite de [total].
  final int discount;

  /// Montant avant la remise globale.
  int get subtotal => total + discount;

  bool get isCredit => type == SaleType.credit;
  bool get isDeferred => status == SaleStatus.deferred;
  bool get isSolde => type == SaleType.credit && status == SaleStatus.completed;

  /// Montant déjà réglé sur ce crédit.
  int get paidAmount => payments?.fold<int>(0, (sum, p) => sum + p.amount) ?? 0;

  /// Montant restant à régler.
  int get remainingAmount => total - paidAmount;

  Map<String, dynamic> toMap() => {
    'type': type.toDb(),
    'status': status.toDb(),
    'total': total,
    'created_at': createdAt.toIso8601String(),
    if (paymentMethod != null) 'payment_method': paymentMethod!.toDb(),
    if (clientId != null) 'client_id': clientId,
    if (userId != null) 'user_id': userId,
    if (userName != null) 'user_name': userName,
    'discount': discount,
  };

  factory Sale.fromMap(Map<String, dynamic> map) => Sale(
    id: map['id'] as String,
    type: map['type'] != null ? SaleType.fromDb(map['type'] as String) : SaleType.sale,
    status: SaleStatus.fromDb(map['status'] as String),
    total: map['total'] as int,
    createdAt: DateTime.parse(map['created_at'] as String),
    paymentMethod: map['payment_method'] != null ? PaymentMethod.fromDb(map['payment_method'] as String) : null,
    clientId: map['client_id'] as String?,
    userId: map['user_id'] as String?,
    userName: map['user_name'] as String?,
    discount: map['discount'] as int? ?? 0,
    client: map['client'] != null ? Client.fromMap(map['client'] as Map<String, dynamic>) : null,
    payments: map['payments'] != null
        ? (map['payments'] as List<dynamic>).map((e) => Payment.fromMap(e as Map<String, dynamic>)).toList()
        : null,
    items: map['items'] != null
        ? (map['items'] as List<dynamic>).map((e) => SaleItem.fromMap(e as Map<String, dynamic>)).toList()
        : null,
    expenses: map['expenses'] != null
        ? (map['expenses'] as List<dynamic>).map((e) => Expense.fromMap(e as Map<String, dynamic>)).toList()
        : null,
  );

  Sale copyWith({
    String? id,
    SaleType? type,
    SaleStatus? status,
    int? total,
    DateTime? createdAt,
    PaymentMethod? paymentMethod,
    String? clientId,
    Client? client,
    List<Payment>? payments,
    List<SaleItem>? items,
    List<Expense>? expenses,
    String? userId,
    String? userName,
    int? discount,
  }) => Sale(
    id: id ?? this.id,
    type: type ?? this.type,
    status: status ?? this.status,
    total: total ?? this.total,
    createdAt: createdAt ?? this.createdAt,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    clientId: clientId ?? this.clientId,
    client: client ?? this.client,
    payments: payments ?? this.payments,
    items: items ?? this.items,
    expenses: expenses ?? this.expenses,
    userId: userId ?? this.userId,
    userName: userName ?? this.userName,
    discount: discount ?? this.discount,
  );

  @override
  List<Object?> get props => [
    id,
    type,
    status,
    total,
    createdAt,
    paymentMethod,
    clientId,
    client,
    payments,
    items,
    expenses,
    userId,
    userName,
    discount,
  ];
}
