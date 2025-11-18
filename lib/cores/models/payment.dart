import 'package:equatable/equatable.dart';

class Payment extends Equatable {
  final int id;
  final int transactionId;
  final int cashierId;
  final int amount;
  final String type;
  final DateTime date;

  const Payment({
    required this.id,
    required this.transactionId,
    required this.cashierId,
    required this.amount,
    required this.type,
    required this.date,
  });

  Payment copyWith({
    int? id,
    int? transactionId,
    int? cashierId,
    int? amount,
    String? type,
    DateTime? date,
  }) {
    return Payment(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      cashierId: cashierId ?? this.cashierId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'transactionId': transactionId,
      'cashierId': cashierId,
      'amount': amount,
      'type': type,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Payment.fromMap(Map<dynamic, dynamic> map) {
    return Payment(
      id: (map['id'] ?? 0) as int,
      transactionId: (map['transactionId'] ?? 0) as int,
      cashierId: (map['cashierId'] ?? 0) as int,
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
      cashierId,
      amount,
      type,
      date,
    ];
  }
}
