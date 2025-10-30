import 'package:equatable/equatable.dart';

class Exit extends Equatable {
  final int id;
  final int stockId;
  final int quantity;
  final String type;
  final String destination;
  final DateTime date;

  const Exit({
    required this.id,
    required this.stockId,
    required this.quantity,
    required this.type,
    required this.destination,
    required this.date,
  });

  Exit copyWith({
    int? id,
    int? stockId,
    int? quantity,
    String? type,
    String? destination,
    DateTime? date,
  }) {
    return Exit(
      id: id ?? this.id,
      stockId: stockId ?? this.stockId,
      quantity: quantity ?? this.quantity,
      type: type ?? this.type,
      destination: destination ?? this.destination,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'stockId': stockId,
      'quantity': quantity,
      'type': type,
      'destination': destination,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Exit.fromMap(Map<dynamic, dynamic> map) {
    return Exit(
      id: (map['id'] ?? 0) as int,
      stockId: (map['stockId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
      type: (map['type'] ?? '') as String,
      destination: (map['destination'] ?? '') as String,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      stockId,
      quantity,
      type,
      destination,
      date,
    ];
  }
}
