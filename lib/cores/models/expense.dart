import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/payment_method.dart';

class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.createdAt,
    this.description,
    this.saleId,
    this.paymentMethod = PaymentMethod.cash,
  });

  final String id;
  final int amount;
  final String? description;
  final String category;
  final DateTime createdAt;

  /// Non null si cette dépense correspond au remboursement d'une vente.
  final String? saleId;

  /// Mode de paiement de la sortie d'argent ; seules les espèces sortent du tiroir.
  final PaymentMethod paymentMethod;

  bool get isRefund => saleId != null;

  factory Expense.fromMap(Map<String, dynamic> map) => Expense(
    id: map['id'] as String,
    amount: map['amount'] as int,
    description: map['description'] as String?,
    category: map['category'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
    saleId: map['sale_id'] as String?,
    paymentMethod: map['payment_method'] != null
        ? PaymentMethod.fromDb(map['payment_method'] as String)
        : PaymentMethod.cash,
  );

  Map<String, dynamic> toMap() => {
    'amount': amount,
    if (description != null) 'description': description,
    'category': category,
    'created_at': createdAt.toIso8601String(),
    if (saleId != null) 'sale_id': saleId,
    'payment_method': paymentMethod.toDb(),
  };

  Expense copyWith({
    String? id,
    int? amount,
    String? description,
    String? category,
    DateTime? createdAt,
    String? saleId,
    PaymentMethod? paymentMethod,
  }) => Expense(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    description: description ?? this.description,
    category: category ?? this.category,
    createdAt: createdAt ?? this.createdAt,
    saleId: saleId ?? this.saleId,
    paymentMethod: paymentMethod ?? this.paymentMethod,
  );

  @override
  List<Object?> get props => [id, amount, description, category, createdAt, saleId, paymentMethod];
}
