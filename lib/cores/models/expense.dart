import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  final int id;
  final int cashierId;
  final int amount;
  final DateTime date;
  final String description;

  const Expense({
    required this.id,
    required this.cashierId,
    required this.amount,
    required this.date,
    required this.description,
  });

  Expense copyWith({
    int? id,
    int? cashierId,
    int? amount,
    DateTime? date,
    String? description,
  }) {
    return Expense(
      id: id ?? this.id,
      cashierId: cashierId ?? this.cashierId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'cashierId': cashierId,
      'amount': amount,
      'date': date.millisecondsSinceEpoch,
      'description': description,
    };
  }

  factory Expense.fromMap(Map<dynamic, dynamic> map) {
    return Expense(
      id: (map['id'] ?? 0) as int,
      cashierId: (map['cashierId'] ?? 0) as int,
      amount: (map['amount'] ?? 0) as int,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
      description: (map['description'] ?? '') as String,
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      cashierId,
      amount,
      date,
      description,
    ];
  }
}
