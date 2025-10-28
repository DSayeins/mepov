class DetailDataToExport {
  final String product;
  final int quantity;
  final int amount;

  DetailDataToExport(
    this.product,
    this.quantity,
    this.amount,
  );

  DetailDataToExport copyWith({
    String? product,
    int? quantity,
    int? amount,
  }) {
    return DetailDataToExport(
      product ?? this.product,
      quantity ?? this.quantity,
      amount ?? this.amount,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'product': product,
      'quantity': quantity,
      'amount': amount,
    };
  }

  factory DetailDataToExport.fromMap(Map<String, dynamic> map) {
    return DetailDataToExport(
      map['product'].toString(),
      int.parse(map['quantity']),
      int.parse(map['amount']),
    );
  }
}
