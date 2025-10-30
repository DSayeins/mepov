import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String name;
  final String description;
  final String barcode;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.barcode,
  });

  Product copyWith({
    int? id,
    String? name,
    String? description,
    String? barcode,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      barcode: barcode ?? this.barcode,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'description': description,
      'barcode': barcode,
    };
  }

  factory Product.fromMap(Map<dynamic, dynamic> map) {
    return Product(
      id: (map['id'] ?? 0) as int,
      name: (map['name'] ?? '') as String,
      description: (map['description'] ?? '???') as String,
      barcode: (map['barcode'] ?? '???') as String,
    );
  }

  @override
  List<Object> get props => [id, name, description, barcode];
}
