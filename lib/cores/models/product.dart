import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String name;
  final String? description;
  final String? barcode;
  final int price;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.barcode,
    required this.price,
  });

  static Product fromMap(Map<String, dynamic> map) {
    return Product(
      id: int.parse(map['id']),
      name: map['name'],
      description: map['description'],
      barcode: map['barcode'],
      price: int.parse(map['price']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'barcode': barcode,
    };
  }

  Product copyWith({
    int? id,
    String? name,
    String? description,
    String? barcode,
    int? price,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      barcode: barcode ?? this.barcode,
      price: price ?? this.price,
    );
  }

  @override
  List<Object?> get props => [id, name, price];
}
