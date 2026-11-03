import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.createdAt,
    this.description,
    this.barcode,
    this.alertThreshold = 0,
    this.purchasePrice,
  });

  final String id;
  final String name;
  final int price;

  /// Prix d'achat unitaire, facultatif : null s'il n'a pas été saisi.
  final int? purchasePrice;
  final int quantity;
  final int alertThreshold;
  final String? description;
  final String? barcode;
  final DateTime createdAt;

  bool get isLowStock => quantity <= alertThreshold;

  /// Rien à vendre : stock nul, ou négatif après un transfert envoyé au-delà du stock restant.
  bool get isOutOfStock => quantity <= 0;

  Map<String, dynamic> toMap() => {
    'name': name,
    'price': price,
    'purchase_price': purchasePrice,
    'quantity': quantity,
    'description': description,
    'barcode': barcode,
    'alert_threshold': alertThreshold,
    'created_at': createdAt.toIso8601String(),
  };

  factory Product.fromMap(Map<String, dynamic> map) => Product(
    id: map['id'] as String,
    name: map['name'] as String,
    price: (map['price'] as num).toInt(),
    purchasePrice: (map['purchase_price'] as num?)?.toInt(),
    quantity: map['quantity'] as int,
    description: map['description'] as String?,
    barcode: map['barcode'] as String?,
    alertThreshold: map['alert_threshold'] as int? ?? 0,
    createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
  );

  Product copyWith({
    String? id,
    String? name,
    int? price,
    int? quantity,
    String? description,
    String? barcode,
    int? alertThreshold,
    int? purchasePrice,
    DateTime? createdAt,
  }) => Product(
    id: id ?? this.id,
    name: name ?? this.name,
    price: price ?? this.price,
    quantity: quantity ?? this.quantity,
    description: description ?? this.description,
    barcode: barcode ?? this.barcode,
    alertThreshold: alertThreshold ?? this.alertThreshold,
    purchasePrice: purchasePrice ?? this.purchasePrice,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  List<Object?> get props => [id, name, price, purchasePrice, quantity, description, barcode, alertThreshold, createdAt];
}
