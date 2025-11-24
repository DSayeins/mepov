// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Payment extends Equatable {
  final int id;
  final int saleId;
  final int cashierId;
  final String method;
  final int amount;
  final DateTime date;

  const Payment({
    required this.id,
    required this.saleId,
    required this.cashierId,
    required this.method,
    required this.amount,
    required this.date,
  });

  Payment copyWith({int? id, int? saleId, int? cashierId, String? method, int? amount, DateTime? date}) {
    return Payment(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      cashierId: cashierId ?? this.cashierId,
      method: method ?? this.method,
      amount: amount ?? this.amount,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'saleId': saleId,
      'cashierId': cashierId,
      'method': method,
      'amount': amount,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Payment.fromMap(Map<dynamic, dynamic> map) {
    return Payment(
      id: (map['id'] ?? 0) as int,
      saleId: (map['saleId'] ?? 0) as int,
      cashierId: (map['cashierId'] ?? 0) as int,
      method: (map['method'] ?? '') as String,
      amount: (map['amount'] ?? 0) as int,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [id, saleId, cashierId, method, amount, date];
  }
}
