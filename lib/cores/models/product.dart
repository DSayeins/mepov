// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String name;
  final String description;
  final String barcode;
  final int quantity;
  final int price;
  final int alert;
  final DateTime date;
  final int categoryId;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.barcode,
    required this.quantity,
    required this.price,
    required this.alert,
    required this.date,
    this.categoryId = 0,
  });

  Product copyWith({
    int? id,
    String? name,
    String? description,
    String? barcode,
    int? quantity,
    int? price,
    int? alert,
    DateTime? date,
    int? categoryId,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      barcode: barcode ?? this.barcode,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      alert: alert ?? this.alert,
      date: date ?? this.date,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'description': description,
      'barcode': barcode,
      'quantity': quantity,
      'price': price,
      'alert': alert,
      'date': date.millisecondsSinceEpoch,
      'categoryId': categoryId,
    };
  }

  factory Product.fromMap(Map<dynamic, dynamic> map) {
    return Product(
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: (map['name'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      barcode: (map['barcode'] ?? '') as String,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      price: (map['price'] as num?)?.toInt() ?? 0,
      alert: (map['alert'] as num?)?.toInt() ?? 0,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] as num?)?.toInt() ?? 0),
      categoryId: (map['categoryId'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object> get props {
    return [id, name, description, barcode, quantity, price, alert, date, categoryId];
  }
}
