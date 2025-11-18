import 'package:equatable/equatable.dart';

class Entry extends Equatable {
  final int id;
  final int productId;
  final int quantity;
  final String type;
  final String origin;
  final DateTime date;

  const Entry({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.type,
    required this.origin,
    required this.date,
  });

  Entry copyWith({
    int? id,
    int? productId,
    int? quantity,
    int? unit,
    String? type,
    String? origin,
    DateTime? date,
  }) {
    return Entry(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      type: type ?? this.type,
      origin: origin ?? this.origin,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'productId': productId,
      'quantity': quantity,
      'type': type,
      'origin': origin,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Entry.fromMap(Map<dynamic, dynamic> map) {
    return Entry(
      id: (map['id'] ?? 0) as int,
      productId: (map['productId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
      type: (map['type'] ?? '') as String,
      origin: (map['origin'] ?? '') as String,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      productId,
      quantity,
      type,
      origin,
      date,
    ];
  }
}
