// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

import 'package:mepov/cores/constantes/convert.dart';

class TransactionHistory extends Equatable {
  final int id;
  final String? firstname;
  final String? lastname;
  final String? username;
  final String type;
  final int brut;
  final int discount;
  final int net;
  final int paid;
  final int remain;
  final DateTime date;
  final String status;

  const TransactionHistory({
    required this.id,
    this.firstname,
    this.lastname,
    this.username,
    required this.type,
    required this.brut,
    required this.discount,
    required this.net,
    required this.paid,
    required this.remain,
    required this.date,
    required this.status,
  });

  TransactionHistory copyWith({
    int? id,
    String? firstname,
    String? lastname,
    String? username,
    String? type,
    int? brut,
    int? discount,
    int? net,
    int? paid,
    int? remain,
    DateTime? date,
    String? status,
  }) {
    return TransactionHistory(
      id: id ?? this.id,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      username: username ?? this.username,
      type: type ?? this.type,
      brut: brut ?? this.brut,
      discount: discount ?? this.discount,
      net: net ?? this.net,
      paid: paid ?? this.paid,
      remain: remain ?? this.remain,
      date: date ?? this.date,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'firstname': firstname,
      'lastname': lastname,
      'username': username,
      'type': type,
      'brut': brut,
      'discount': discount,
      'net': net,
      'paid': paid,
      'remain': remain,
      'date': date.millisecondsSinceEpoch,
      'status': status,
    };
  }

  factory TransactionHistory.fromMap(Map<dynamic, dynamic> map) {
    final date = DateTime.fromMillisecondsSinceEpoch(_n(map['date']));

    return TransactionHistory(
      id: _n(map['id']),
      firstname: map['firstname'] != null ? '${map['firstname']}' : null,
      lastname: map['lastname'] != null ? '${map['lastname']}' : null,
      username: map['username'] != null ? '${map['username']}' : null,
      type: (map['type'] ?? '') as String,
      brut: _n(map['brut']),
      discount: _n(map['discount']),
      net: _n(map['net']),
      paid: _n(map['paid']),
      remain: _n(map['remain']),
      date: Convert.dateTimeToDate(date),
      status: (map['status'] ?? '') as String,
    );
  }

  static int _n(dynamic v, [int fallback = 0]) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is double) return v.toInt();
    final s = v.toString().trim();
    return int.tryParse(s) ?? double.tryParse(s)?.toInt() ?? fallback;
  }

  String get fullname {
    if (firstname == null && lastname == null) {
      return "Anonyme";
    }

    return "$firstname $lastname";
  }

  @override
  List<Object> get props {
    return [id, type, brut, discount, net, paid, remain, date, status];
  }
}
