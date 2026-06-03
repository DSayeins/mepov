import 'package:equatable/equatable.dart';
import 'package:mepov/cores/dtos/product_dto.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    this.description,
    this.barcode,
    this.alertThreshold = 0,
  });

  final int id;
  final String name;
  final double price;
  final int quantity;
  final int alertThreshold;
  final String? description;
  final String? barcode;

  bool get isLowStock => quantity <= alertThreshold;

  ProductDto toDto() => ProductDto(
    id: id,
    name: name,
    price: price,
    quantity: quantity,
    alertThreshold: alertThreshold,
    description: description,
    barcode: barcode,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'price': price,
    'quantity': quantity,
    'description': description,
    'barcode': barcode,
    'alert_threshold': alertThreshold,
  };

  factory Product.fromMap(Map<String, dynamic> map) => Product(
    id: map['id'] as int,
    name: map['name'] as String,
    price: (map['price'] as num).toDouble(),
    quantity: map['quantity'] as int,
    description: map['description'] as String?,
    barcode: map['barcode'] as String?,
    alertThreshold: map['alert_threshold'] as int? ?? 0,
  );

  Product copyWith({
    int? id,
    String? name,
    double? price,
    int? quantity,
    String? description,
    String? barcode,
    int? alertThreshold,
  }) => Product(
    id: id ?? this.id,
    name: name ?? this.name,
    price: price ?? this.price,
    quantity: quantity ?? this.quantity,
    description: description ?? this.description,
    barcode: barcode ?? this.barcode,
    alertThreshold: alertThreshold ?? this.alertThreshold,
  );

  @override
  List<Object?> get props => [id, name, price, quantity, description, barcode, alertThreshold];
}
