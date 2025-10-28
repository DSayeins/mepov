class StockHistory {
  final int id;
  final int stockId;
  final int quantity;
  final String title;
  final DateTime date;
  final String? origin;
  final String? destination;

  StockHistory({
    this.id = 0,
    required this.stockId,
    required this.quantity,
    required this.title,
    required this.date,
    this.destination,
    this.origin,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'stock_id': stockId,
      'quantity': quantity,
      'title': title,
      'date': date,
      'origin': origin,
      'destination': destination,
    };
  }

  static StockHistory fromMap(Map<String, dynamic> map) {
    return StockHistory(
      id: int.parse(map['id']),
      stockId: int.parse(map['stock_id']),
      quantity: int.parse(map['quantity']),
      title: map['title'],
      date: DateTime.parse(map['date']),
      destination: map['destination'].toString(),
      origin: map['origin'].toString(),
    );
  }

  StockHistory copyWith({
    int? id,
    int? stockId,
    int? quantity,
    String? title,
    DateTime? date,
    String? origin,
    String? destination,
  }) {
    return StockHistory(
      id: id ?? this.id,
      stockId: stockId ?? this.stockId,
      quantity: quantity ?? this.quantity,
      title: title ?? this.title,
      date: date ?? this.date,
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
    );
  }
}
