// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Cashier extends Equatable {
  final int id;
  final String number;
  final DateTime date;
  final int amount;
  final int expense;

  const Cashier({
    required this.id,
    required this.number,
    required this.date,
    required this.amount,
    required this.expense,
  });

  Cashier copyWith({
    int? id,
    String? number,
    DateTime? date,
    int? amount,
    int? expense,
  }) {
    return Cashier(
      id: id ?? this.id,
      number: number ?? this.number,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      expense: expense ?? this.expense,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'number': number,
      'date': date.millisecondsSinceEpoch,
      'amount': amount,
      'expense': expense,
    };
  }

  factory Cashier.fromMap(Map<dynamic, dynamic> map) {
    return Cashier(
      id: (map['id'] ?? 0) as int,
      number: (map['number'] ?? '') as String,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
      amount: (map['amount'] ?? 0) as int,
      expense: (map['expense'] ?? 0) as int,
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      number,
      date,
    ];
  }
}
