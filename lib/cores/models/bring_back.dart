class BringBack {
  final int id;
  final int productId;
  final int quantity;
  final int amount;
  final String description;
  final DateTime date;
  final String productName;
  final String productDesc;

  BringBack({
    this.id = 0,
    this.productName = '',
    this.productDesc = '',
    required this.productId,
    required this.quantity,
    required this.amount,
    required this.description,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'quantity': quantity,
      'amount': amount,
      'description': description,
      'date': date,
      'product_name': productName,
      'product_description': productDesc,
    };
  }

  factory BringBack.fromMap(Map<String, dynamic> map) {
    return BringBack(
      id: int.parse(map['id']),
      productId: int.parse(map['product_id']),
      quantity: int.parse(map['quantity']),
      amount: int.parse(map['amount']),
      description: map['description'].toString(),
      date: DateTime.parse(map['date']),
      productName: map['product_name'].toString(),
      productDesc: map['product_description'].toString(),
    );
  }

  BringBack copyWith({
    int? id,
    int? productId,
    int? quantity,
    int? amount,
    String? description,
    DateTime? date,
    String? productName,
    String? productDesc,
  }) {
    return BringBack(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
      productName: productName ?? this.productName,
      productDesc: productDesc ?? this.productDesc,
    );
  }
}
