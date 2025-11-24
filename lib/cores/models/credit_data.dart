// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class CreditData extends Equatable {
  final int id;
  final String firstname;
  final String lastname;
  final String phone;
  final int brut;
  final int discount;
  final int net;
  final int remain;
  final String status;
  final DateTime date;

  const CreditData({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.phone,
    required this.brut,
    required this.discount,
    required this.net,
    required this.remain,
    required this.status,
    required this.date,
  });

  CreditData copyWith({
    int? id,
    String? firstname,
    String? lastname,
    String? phone,
    int? brut,
    int? discount,
    int? net,
    int? remain,
    String? status,
    DateTime? date,
  }) {
    return CreditData(
      id: id ?? this.id,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      phone: phone ?? this.phone,
      brut: brut ?? this.brut,
      discount: discount ?? this.discount,
      net: net ?? this.net,
      remain: remain ?? this.remain,
      status: status ?? this.status,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'firstname': firstname,
      'lastname': lastname,
      'phone': phone,
      'brut': brut,
      'discount': discount,
      'net': net,
      'remain': remain,
      'status': status,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory CreditData.fromMap(Map<String, dynamic> map) {
    return CreditData(
      id: (map['id'] ?? 0) as int,
      firstname: (map['firstname'] ?? '') as String,
      lastname: (map['lastname'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      brut: (map['brut'] ?? 0) as int,
      discount: (map['discount'] ?? 0) as int,
      net: (map['net'] ?? 0) as int,
      remain: (map['remain'] ?? 0) as int,
      status: (map['status'] ?? '') as String,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int),
    );
  }

  String get fullname => "$firstname $lastname";

  @override
  List<Object> get props {
    return [id, firstname, lastname, phone, brut, discount, net, remain, status, date];
  }
}
