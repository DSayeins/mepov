import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String name;
  final String description;
  final String barcode;
  final int quantity;
  final int price;
  final DateTime date;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.barcode,
    required this.quantity,
    required this.price,
    required this.date,
  });

  Product copyWith({
    int? id,
    String? name,
    String? description,
    String? barcode,
    int? quantity,
    int? price,
    DateTime? date,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      barcode: barcode ?? this.barcode,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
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
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      name,
      description,
      barcode,
      quantity,
      price,
      date,
    ];
  }
}
