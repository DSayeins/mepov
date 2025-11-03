// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Payment extends Equatable {
  final int id;
  final int cashierId;
  final int net;
  final int discount;
  final int brut;
  final DateTime date;
  final String type;

  const Payment(
      {required this.id,
      required this.cashierId,
      required this.net,
      required this.discount,
      required this.brut,
      required this.date,
      required this.type});

  Payment copyWith({
    int? id,
    int? cashierId,
    int? net,
    int? discount,
    int? brut,
    DateTime? date,
    String? type,
  }) {
    return Payment(
      id: id ?? this.id,
      cashierId: cashierId ?? this.cashierId,
      net: net ?? this.net,
      discount: discount ?? this.discount,
      brut: brut ?? this.brut,
      date: date ?? this.date,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'cashierId': cashierId,
      'net': net,
      'discount': discount,
      'brut': brut,
      'date': date.millisecondsSinceEpoch,
      'type': type,
    };
  }

  factory Payment.fromMap(Map<dynamic, dynamic> map) {
    return Payment(
      id: (map['id'] ?? 0) as int,
      cashierId: (map['cashierId'] ?? 0) as int,
      net: (map['net'] ?? 0) as int,
      discount: (map['discount'] ?? 0) as int,
      brut: (map['brut'] ?? 0) as int,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
      type: (map['type'] ?? '') as String,
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      cashierId,
      net,
      discount,
      brut,
      date,
      type,
    ];
  }
}
