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

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.barcode,
    required this.quantity,
    required this.price,
    required this.alert,
    required this.date,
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
    };
  }

  factory Product.fromMap(Map<dynamic, dynamic> map) {
    return Product(
      id: (map['id'] ?? 0) as int,
      name: (map['name'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      barcode: (map['barcode'] ?? '') as String,
      quantity: (map['quantity'] ?? 0) as int,
      price: (map['price'] ?? 0) as int,
      alert: (map['alert'] ?? 0) as int,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [id, name, description, barcode, quantity, price, alert, date];
  }
}
