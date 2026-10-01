import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/payment_method.dart';

class Payment extends Equatable {
  const Payment({
    required this.id,
    required this.saleId,
    required this.amount,
    required this.paymentMethod,
    required this.createdAt,
  });

  final String id;
  final String saleId;
  final int amount;
  final PaymentMethod paymentMethod;
  final DateTime createdAt;

  factory Payment.fromMap(Map<String, dynamic> map) => Payment(
    id: map['id'] as String,
    saleId: map['sale_id'] as String,
    amount: map['amount'] as int,
    paymentMethod: PaymentMethod.fromDb(map['payment_method'] as String),
    createdAt: DateTime.parse(map['created_at'] as String),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'sale_id': saleId,
    'amount': amount,
    'payment_method': paymentMethod.toDb(),
    'created_at': createdAt.toIso8601String(),
  };

  Payment copyWith({String? id, String? saleId, int? amount, PaymentMethod? paymentMethod, DateTime? createdAt}) =>
      Payment(
        id: id ?? this.id,
        saleId: saleId ?? this.saleId,
        amount: amount ?? this.amount,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        createdAt: createdAt ?? this.createdAt,
      );

  @override
  List<Object> get props => [id, saleId, amount, paymentMethod, createdAt];
}
