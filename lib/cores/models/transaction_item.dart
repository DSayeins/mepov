// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class TransactionItem extends Equatable {
  final int id;
  final int productId;
  final int transactionId;
  final int quantity;

  const TransactionItem({
    required this.id,
    required this.productId,
    required this.transactionId,
    required this.quantity,
  });

  TransactionItem copyWith({
    int? id,
    int? productId,
    int? transactionId,
    int? quantity,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      transactionId: transactionId ?? this.transactionId,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'productId': productId,
      'transactionId': transactionId,
      'quantity': quantity,
    };
  }

  factory TransactionItem.fromMap(Map<dynamic, dynamic> map) {
    return TransactionItem(
      id: (map['id'] ?? 0) as int,
      productId: (map['productId'] ?? 0) as int,
      transactionId: (map['transactionId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
    );
  }

  @override
  List<Object> get props => [id, productId, transactionId, quantity];
}
