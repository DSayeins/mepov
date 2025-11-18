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
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory TransactionHistory.fromMap(Map<String, dynamic> map) {
    return TransactionHistory(
      id: (map['id'] ?? 0) as int,
      firstname: map['firstname'] != null ? map['firstname'] as String : null,
      lastname: map['lastname'] != null ? map['lastname'] as String : null,
      username: map['username'] != null ? map['username'] as String : null,
      type: (map['type'] ?? '') as String,
      brut: (map['brut'] ?? 0) as int,
      discount: (map['discount'] ?? 0) as int,
      net: (map['net'] ?? 0) as int,
      date: Convert.dateTimeToDate(
          DateTime.fromMillisecondsSinceEpoch((map['date'] ?? 0) as int)),
      status: (map['status'] ?? '') as String,
    );
  }

  String get fullname {
    if (firstname == null && lastname == null) {
      return "anonyme";
    }

    return "$firstname $lastname";
  }

  @override
  List<Object> get props {
    return [
      id,
      type,
      brut,
      discount,
      net,
      date,
    ];
  }
}
