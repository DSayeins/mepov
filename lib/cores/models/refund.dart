// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Refund extends Equatable {
  final int id;
  final int cashierId;
  final int saleId;
  final int brut;
  final int discount;
  final int net;
  final String description;
  final DateTime date;

  const Refund({
    required this.id,
    required this.cashierId,
    required this.saleId,
    required this.brut,
    required this.discount,
    required this.net,
    required this.description,
    required this.date,
  });

  Refund copyWith({int? id, int? cashierId, int? saleId, int? brut, int? discount, int? net, String? description, DateTime? date}) {
    return Refund(
      id: id ?? this.id,
      cashierId: cashierId ?? this.cashierId,
      saleId: saleId ?? this.saleId,
      brut: brut ?? this.brut,
      discount: discount ?? this.discount,
      net: net ?? this.net,
      description: description ?? this.description,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'cashierId': cashierId,
      'saleId': saleId,
      'brut': brut,
      'discount': discount,
      'net': net,
      'description': description,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Refund.fromMap(Map<dynamic, dynamic> map) {
    return Refund(
      id: (map['id'] ?? 0) as int,
      cashierId: (map['cashierId'] ?? 0) as int,
      saleId: (map['saleId'] ?? 0) as int,
      brut: (map['brut'] ?? 0) as int,
      discount: (map['discount'] ?? 0) as int,
      net: (map['net'] ?? 0) as int,
      description: (map['description'] ?? '') as String,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props {
    return [id, cashierId, saleId, brut, discount, net, description, date];
  }
}
