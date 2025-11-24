// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Cashier extends Equatable {
  final int id;
  final String number;
  final int payment;
  final int expense;
  final int refund;
  final int total;
  final DateTime date;

  const Cashier({
    required this.id,
    required this.number,
    required this.payment,
    required this.expense,
    required this.refund,
    required this.total,
    required this.date,
  });

  Cashier copyWith({int? id, String? number, int? payment, int? expense, int? refund, int? total, DateTime? date}) {
    return Cashier(
      id: id ?? this.id,
      number: number ?? this.number,
      payment: payment ?? this.payment,
      expense: expense ?? this.expense,
      refund: refund ?? this.refund,
      total: total ?? this.total,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'number': number,
      'payment': payment,
      'expense': expense,
      'refund': refund,
      'total': total,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Cashier.fromMap(Map<dynamic, dynamic> map) {
    return Cashier(
      id: (map['id'] ?? 0) as int,
      number: (map['number'] ?? '') as String,
      payment: (map['payment'] ?? 0) as int,
      expense: (map['expense'] ?? 0) as int,
      refund: (map['refund'] ?? 0) as int,
      total: (map['total'] ?? 0) as int,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [id, number, payment, expense, refund, total, date];
  }
}
