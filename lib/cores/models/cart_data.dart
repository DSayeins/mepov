// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class CartData extends Equatable {
  final int productId;
  final String name;
  final String description;
  final int quantity;
  final int price;
  final int max;
  final int discount;

  const CartData({
    required this.productId,
    required this.name,
    required this.description,
    required this.quantity,
    required this.price,
    required this.max,
    required this.discount,
  });

  CartData copyWith({
    int? productId,
    String? name,
    String? description,
    int? quantity,
    int? price,
    int? max,
    int? discount,
  }) {
    return CartData(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      max: max ?? this.max,
      discount: discount ?? this.discount,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'description': description,
      'quantity': quantity,
      'price': price,
      'max': max,
      'discount': discount,
    };
  }

  int get totalPrice => (price * quantity) - discount;

  factory CartData.fromMap(Map<String, dynamic> map) {
    return CartData(
      productId: (map['id'] ?? 0) as int,
      name: (map['name'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      quantity: (map['quantity'] ?? 0) as int,
      price: (map['price'] ?? 0) as int,
      max: (map['max'] ?? 0) as int,
      discount: (map['discount'] ?? 0) as int,
    );
  }

  @override
  List<Object> get props {
    return [productId, name];
  }
}
