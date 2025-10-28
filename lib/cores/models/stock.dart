import 'package:equatable/equatable.dart';

class Stock extends Equatable {
  final int id;
  final int productId;
  final int quantity;
  final String? name;
  final String? description;
  final int? price;
  final String? code;

  const Stock({
    required this.id,
    required this.productId,
    required this.quantity,
    this.name,
    this.description,
    this.price,
    this.code,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'quantity': quantity,
    };
  }

  static Stock fromMap(Map<String, dynamic> map) {
    return Stock(
      id: int.parse(map['id']),
      productId: int.parse(map['product_id']),
      quantity: int.parse(map['quantity'] ?? '0'),
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: int.parse(map['price'] ?? '0'),
      code: map['code'] ?? '',
    );
  }

  @override
  List<Object?> get props => [id, productId];

  Stock copyWith({
    int? id,
    int? productId,
    int? quantity,
    String? name,
    String? description,
    int? price,
    String? code,
  }) {
    return Stock(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      code: code ?? this.code,
    );
  }
}
