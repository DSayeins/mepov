// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Cart extends Equatable {
  final int id;
  final int productId;
  final int paymentId;
  final int quantity;

  const Cart({
    required this.id,
    required this.productId,
    required this.paymentId,
    required this.quantity,
  });

  Cart copyWith({
    int? id,
    int? productId,
    int? paymentId,
    int? quantity,
  }) {
    return Cart(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      paymentId: paymentId ?? this.paymentId,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'productId': productId,
      'paymentId': paymentId,
      'quantity': quantity,
    };
  }

  factory Cart.fromMap(Map<String, dynamic> map) {
    return Cart(
      id: (map['id'] ?? 0) as int,
      productId: (map['productId'] ?? 0) as int,
      paymentId: (map['paymentId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
    );
  }

  @override
  List<Object> get props => [id, productId, paymentId, quantity];
}
