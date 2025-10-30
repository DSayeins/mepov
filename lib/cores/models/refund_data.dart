// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/refund.dart';

class RefundData extends Equatable {
  final int id;
  final int productId;
  final int quantity;
  final int amount;
  final String description;
  final DateTime date;
  final String productName;
  final String productDescription;

  const RefundData({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.amount,
    required this.description,
    required this.date,
    required this.productName,
    required this.productDescription,
  });

  RefundData copyWith({
    int? id,
    int? productId,
    int? quantity,
    int? amount,
    String? description,
    DateTime? date,
    String? productName,
    String? productDescription,
  }) {
    return RefundData(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
      productName: productName ?? this.productName,
      productDescription: productDescription ?? this.productDescription,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'productId': productId,
      'quantity': quantity,
      'amount': amount,
      'description': description,
      'date': date.millisecondsSinceEpoch,
      'productName': productName,
      'productDescription': productDescription,
    };
  }

  factory RefundData.fromMap(Map<String, dynamic> map) {
    return RefundData(
      id: (map['id'] ?? 0) as int,
      productId: (map['productId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
      amount: (map['amount'] ?? 0) as int,
      description: (map['description'] ?? '') as String,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
      productName: (map['productName'] ?? '') as String,
      productDescription: (map['productDescription'] ?? '') as String,
    );
  }

  Refund toRefund() {
    return Refund(
      id: id,
      amount: amount,
      description: description,
      date: date,
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      productId,
      quantity,
      amount,
      description,
      date,
      productName,
      productDescription,
    ];
  }
}
