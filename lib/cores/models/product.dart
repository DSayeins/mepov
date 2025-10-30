import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String name;
  final String? description;
  final String? barcode;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.barcode,
  });

  static Product fromMap(Map<dynamic, dynamic> map) {
    return Product(
      id: int.parse(map['id']),
      name: map['name'],
      description: map['description'],
      barcode: map['barcode'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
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
    );
  }

  @override
  List<Object?> get props => [id, name];
}
