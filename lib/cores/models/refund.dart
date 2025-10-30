import 'package:equatable/equatable.dart';

class Refund extends Equatable {
  final int id;
  final int amount;
  final String description;
  final DateTime date;

  const Refund({
    required this.id,
    required this.amount,
    required this.description,
    required this.date,
  });

  Refund copyWith({
    int? id,
    int? productId,
    int? quantity,
    int? amount,
    String? description,
    DateTime? date,
  }) {
    return Refund(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'amount': amount,
      'description': description,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Refund.fromMap(Map<dynamic, dynamic> map) {
    return Refund(
      id: (map['id'] ?? 0) as int,
      amount: (map['amount'] ?? 0) as int,
      description: (map['description'] ?? '') as String,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      amount,
      description,
      date,
    ];
  }
}
