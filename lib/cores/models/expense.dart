import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  final int id;
  final int cashRegisterId;
  final int amount;
  final DateTime date;
  final String description;

  const Expense({
    required this.id,
    required this.cashRegisterId,
    required this.amount,
    required this.date,
    required this.description,
  });

  Expense copyWith({
    int? id,
    int? cashRegisterId,
    int? amount,
    DateTime? date,
    String? description,
  }) {
    return Expense(
      id: id ?? this.id,
      cashRegisterId: cashRegisterId ?? this.cashRegisterId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'cashRegisterId': cashRegisterId,
      'amount': amount,
      'date': date.millisecondsSinceEpoch,
      'description': description,
    };
  }

  factory Expense.fromMap(Map<dynamic, dynamic> map) {
    return Expense(
      id: (map['id'] ?? 0) as int,
      cashRegisterId: (map['cashRegisterId'] ?? 0) as int,
      amount: (map['amount'] ?? 0) as int,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
      description: (map['description'] ?? '') as String,
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      cashRegisterId,
      amount,
      date,
      description,
    ];
  }
}
