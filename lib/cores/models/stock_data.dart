// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/stock.dart';

class StockData extends Equatable {
  final int id;
  final int productId;
  final int quantity;
  final String name;
  final String description;
  final String barcode;
  final int price;

  const StockData({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.name,
    required this.description,
    required this.barcode,
    required this.price,
  });

  StockData copyWith({
    int? id,
    int? productId,
    int? quantity,
    String? name,
    String? description,
    String? barcode,
    int? price,
  }) {
    return StockData(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      name: name ?? this.name,
      description: description ?? this.description,
      barcode: barcode ?? this.barcode,
      price: price ?? this.price,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'productId': productId,
      'quantity': quantity,
      'name': name,
      'description': description,
      'barcode': barcode,
      'price': price,
    };
  }

  factory StockData.fromMap(Map<String, dynamic> map) {
    return StockData(
      id: (map['id'] ?? 0) as int,
      productId: (map['productId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
      name: (map['name'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      barcode: (map['barcode'] ?? '') as String,
      price: (map['price'] ?? 0) as int,
    );
  }

  Stock toStock() => Stock(
        id: id,
        productId: productId,
        quantity: quantity,
        price: price,
      );

  @override
  List<Object> get props {
    return [
      id,
      productId,
      quantity,
      name,
      description,
      barcode,
      price,
    ];
  }
}
