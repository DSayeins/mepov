// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Payment extends Equatable {
  final int id;
  final int transactionId;
  final int amount;
  final String type;
  final DateTime date;

  const Payment({
    required this.id,
    required this.transactionId,
    required this.amount,
    required this.type,
    required this.date,
  });

  Payment copyWith({
    int? id,
    int? transactionId,
    int? amount,
    String? type,
    DateTime? date,
  }) {
    return Payment(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'transactionId': transactionId,
      'amount': amount,
      'type': type,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: (map['id'] ?? 0) as int,
      transactionId: (map['transactionId'] ?? 0) as int,
      amount: (map['amount'] ?? 0) as int,
      type: (map['type'] ?? '') as String,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      transactionId,
      amount,
      type,
      date,
    ];
  }
}
