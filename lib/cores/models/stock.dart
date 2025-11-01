// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Stock extends Equatable {
  final int id;
  final int productId;
  final int quantity;
  final int price;

  const Stock({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.price,
  });

  Stock copyWith({
    int? id,
    int? productId,
    int? quantity,
    int? price,
  }) {
    return Stock(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'productId': productId,
      'quantity': quantity,
      'price': price,
    };
  }

  factory Stock.fromMap(Map<dynamic, dynamic> map) {
    return Stock(
      id: (map['id'] ?? 0) as int,
      productId: (map['productId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
      price: (map['price'] ?? 0) as int,
    );
  }

  @override
  List<Object> get props => [id, productId, quantity];
}
