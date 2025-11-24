// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Movement extends Equatable {
  final int id;
  final int productId;
  final int quantity;
  final String origin;
  final String destination;
  final String type;
  final String description;
  final DateTime date;

  const Movement({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.origin,
    required this.destination,
    required this.type,
    required this.description,
    required this.date,
  });

  Movement copyWith({
    int? id,
    int? productId,
    int? quantity,
    String? origin,
    String? destination,
    String? type,
    String? description,
    DateTime? date,
  }) {
    return Movement(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      type: type ?? this.type,
      description: description ?? this.description,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'productId': productId,
      'quantity': quantity,
      'origin': origin,
      'destination': destination,
      'type': type,
      'description': description,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Movement.fromMap(Map<dynamic, dynamic> map) {
    return Movement(
      id: (map['id'] ?? 0) as int,
      productId: (map['productId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
      origin: (map['origin'] ?? '') as String,
      destination: (map['destination'] ?? '') as String,
      type: (map['type'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [id, productId, quantity, origin, destination, type, description, date];
  }
}
