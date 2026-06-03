class ProductDto {
  const ProductDto({
    required this.name,
    required this.price,
    required this.quantity,
    required this.alertThreshold,
    this.id,
    this.description,
    this.barcode,
  });

  final int? id;
  final String name;
  final double price;
  final int quantity;
  final int alertThreshold;
  final String? description;
  final String? barcode;

  Map<String, dynamic> toMap() => {
    'name': name,
    'price': price,
    'quantity': quantity,
    'alert_threshold': alertThreshold,
    if (description != null) 'description': description,
    if (barcode != null) 'barcode': barcode,
  };
}
