import 'package:equatable/equatable.dart';

class Credit extends Equatable {
  final int id;
  final int customerId;
  final int paymentId;
  final int paid;
  final int remain;
  final DateTime date;

  const Credit({
    required this.id,
    required this.customerId,
    required this.paymentId,
    required this.paid,
    required this.remain,
    required this.date,
  });

  Credit copyWith({
    int? id,
    int? customerId,
    int? paymentId,
    int? paid,
    int? remain,
    DateTime? date,
  }) {
    return Credit(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      paymentId: paymentId ?? this.paymentId,
      paid: paid ?? this.paid,
      remain: remain ?? this.remain,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'customerId': customerId,
      'paymentId': paymentId,
      'paid': paid,
      'remain': remain,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Credit.fromMap(Map<String, dynamic> map) {
    return Credit(
      id: (map['id'] ?? 0) as int,
      customerId: (map['customerId'] ?? 0) as int,
      paymentId: (map['paymentId'] ?? 0) as int,
      paid: (map['paid'] ?? 0) as int,
      remain: (map['remain'] ?? 0) as int,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      customerId,
      paymentId,
      paid,
      remain,
      date,
    ];
  }
}
