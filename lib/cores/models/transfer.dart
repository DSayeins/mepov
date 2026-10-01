import 'package:equatable/equatable.dart';

class Transfer extends Equatable {
  const Transfer({
    required this.id,
    required this.fromShop,
    required this.toShop,
    required this.productName,
    required this.quantity,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String fromShop;
  final String toShop;
  final String productName;
  final int quantity;
  final String status;
  final DateTime createdAt;

  factory Transfer.fromMap(Map<String, dynamic> map) => Transfer(
    id: map['id'].toString(),
    fromShop: (map['from_shop'] ?? map['fromShop']) as String,
    toShop: (map['to_shop'] ?? map['toShop']) as String,
    productName: (map['product_name'] ?? map['productName']) as String,
    quantity: map['quantity'] as int,
    status: map['status'] as String? ?? 'pending',
    createdAt: map['created_at'] != null ? DateTime.parse(map['created_at'] as String) : DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'from_shop': fromShop,
    'to_shop': toShop,
    'product_name': productName,
    'quantity': quantity,
    'status': status,
    'created_at': createdAt.toIso8601String(),
  };

  Transfer copyWith({String? status}) => Transfer(
    id: id,
    fromShop: fromShop,
    toShop: toShop,
    productName: productName,
    quantity: quantity,
    status: status ?? this.status,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [id, fromShop, toShop, productName, quantity, status, createdAt];
}
