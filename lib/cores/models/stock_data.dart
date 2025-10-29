// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class StockData extends Equatable {
  final int id;
  final int productId;
  final int quantity;
  final String name;
  final String description;
  final int price;
  final String barcode;

  const StockData({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.name,
    required this.description,
    required this.price,
    required this.barcode,
  });

  StockData copyWith({
    int? id,
    int? productId,
    int? quantity,
    String? name,
    String? description,
    int? price,
    String? barcode,
  }) {
    return StockData(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      barcode: barcode ?? this.barcode,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'productId': productId,
      'quantity': quantity,
      'name': name,
      'description': description,
      'price': price,
      'barcode': barcode,
    };
  }

  factory StockData.fromMap(Map<String, dynamic> map) {
    return StockData(
      id: (map['id'] ?? 0) as int,
      productId: (map['productId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
      name: (map['name'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      price: (map['price'] ?? 0) as int,
      barcode: (map['barcode'] ?? '') as String,
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      productId,
      quantity,
      name,
      description,
      price,
      barcode,
    ];
  }
}
