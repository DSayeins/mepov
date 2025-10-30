import 'package:equatable/equatable.dart';

class Entry extends Equatable {
  final int id;
  final int stockId;
  final int quantity;
  final int unit;
  final String type;
  final String origin;
  final DateTime date;

  const Entry({
    required this.id,
    required this.stockId,
    required this.quantity,
    required this.unit,
    required this.type,
    required this.origin,
    required this.date,
  });

  Entry copyWith({
    int? id,
    int? stockId,
    int? quantity,
    int? unit,
    String? type,
    String? origin,
    DateTime? date,
  }) {
    return Entry(
      id: id ?? this.id,
      stockId: stockId ?? this.stockId,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      type: type ?? this.type,
      origin: origin ?? this.origin,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'stockId': stockId,
      'quantity': quantity,
      'unit': unit,
      'type': type,
      'origin': origin,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Entry.fromMap(Map<dynamic, dynamic> map) {
    return Entry(
      id: (map['id'] ?? 0) as int,
      stockId: (map['stockId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
      unit: (map['unit'] ?? 0) as int,
      type: (map['type'] ?? '') as String,
      origin: (map['origin'] ?? '') as String,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      stockId,
      quantity,
      unit,
      type,
      origin,
      date,
    ];
  }
}
