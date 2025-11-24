// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Sale extends Equatable {
  final int id;
  final int? customerId;
  final int? userId;
  final int brut;
  final int discount;
  final int net;
  final String status;
  final String type;
  final int remain;
  final DateTime date;

  const Sale({
    required this.id,
    this.customerId,
    this.userId,
    required this.brut,
    required this.discount,
    required this.net,
    required this.status,
    required this.type,
    required this.remain,
    required this.date,
  });

  Sale copyWith({
    int? id,
    int? customerId,
    int? userId,
    int? brut,
    int? discount,
    int? net,
    String? status,
    String? type,
    int? remain,
    DateTime? date,
  }) {
    return Sale(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      userId: userId ?? this.userId,
      brut: brut ?? this.brut,
      discount: discount ?? this.discount,
      net: net ?? this.net,
      status: status ?? this.status,
      type: type ?? this.type,
      remain: remain ?? this.remain,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'customerId': customerId,
      'userId': userId,
      'brut': brut,
      'discount': discount,
      'net': net,
      'status': status,
      'type': type,
      'remain': remain,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Sale.fromMap(Map<dynamic, dynamic> map) {
    return Sale(
      id: (map['id'] ?? 0) as int,
      customerId: map['customerId'] != null ? map['customerId'] as int : null,
      userId: map['userId'] != null ? map['userId'] as int : null,
      brut: (map['brut'] ?? 0) as int,
      discount: (map['discount'] ?? 0) as int,
      net: (map['net'] ?? 0) as int,
      status: (map['status'] ?? '') as String,
      type: (map['type'] ?? '') as String,
      remain: (map['remain'] ?? 0) as int,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [id, brut, discount, net, status, type, remain, date];
  }
}
