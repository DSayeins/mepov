import 'package:equatable/equatable.dart';

class Transaction extends Equatable {
  final int id;
  final int? customerId;
  final int? userId;
  final int brut;
  final int discount;
  final int net;
  final DateTime date;
  final String status;
  final String type;
  final String description;

  const Transaction({
    required this.id,
    this.customerId,
    this.userId,
    required this.brut,
    required this.discount,
    required this.net,
    required this.date,
    required this.status,
    required this.type,
    required this.description,
  });

  Transaction copyWith({
    int? id,
    int? cashierId,
    int? customerId,
    int? userId,
    int? brut,
    int? discount,
    int? net,
    DateTime? date,
    String? type,
    String? status,
    String? description,
  }) {
    return Transaction(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      userId: userId ?? this.userId,
      brut: brut ?? this.brut,
      discount: discount ?? this.discount,
      net: net ?? this.net,
      date: date ?? this.date,
      type: type ?? this.type,
      status: status ?? this.status,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'customerId': customerId,
      'userId': userId,
      'brut': brut,
      'discount': discount,
      'net': net,
      'date': date.millisecondsSinceEpoch,
      'type': type,
      'status': status,
    };
  }

  factory Transaction.fromMap(Map<dynamic, dynamic> map) {
    return Transaction(
      id: (map['id'] ?? 0) as int,
      customerId: map['customerId'] != null ? map['customerId'] as int : null,
      userId: map['userId'] != null ? map['userId'] as int : null,
      brut: (map['brut'] ?? 0) as int,
      discount: (map['discount'] ?? 0) as int,
      net: (map['net'] ?? 0) as int,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
      type: (map['type'] ?? '') as String,
      status: (map['status'] ?? '') as String,
      description: (map['description'] ?? '') as String,
    );
  }

  @override
  List<Object> get props {
    return [
      id,
      brut,
      discount,
      net,
      date,
      type,
      status,
      description,
    ];
  }
}
