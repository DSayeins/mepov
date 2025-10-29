import 'package:equatable/equatable.dart';

class Cashier extends Equatable {
  final int? id;
  final String number;
  final DateTime date;
  final int amount;
  final int spent;

  const Cashier({
    required this.id,
    required this.number,
    required this.date,
    required this.amount,
    required this.spent,
  });

  Map<String, dynamic> toMap() {
    return {
      'number': number,
      'date': date,
      'amount': amount,
      'spent': spent,
    };
  }

  factory Cashier.fromMap(Map<String, dynamic> map) {
    return Cashier(
      id: int.parse(map['id'] ?? 0),
      number: map['number'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now()),
      amount: int.parse(map['amount'] ?? 0),
      spent: int.parse(map['spent'] ?? 0),
    );
  }

  Cashier copyWith({
    int? id,
    String? number,
    DateTime? date,
    int? amount,
    int? spent,
  }) {
    return Cashier(
      id: id ?? this.id,
      number: number ?? this.number,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      spent: spent ?? this.spent,
    );
  }

  @override
  List<Object?> get props => [id];
}
