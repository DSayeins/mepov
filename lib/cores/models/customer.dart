// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  final int id;
  final String firstname;
  final String lastname;
  final String city;
  final String phone;

  const Customer({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.city,
    required this.phone,
  });

  Customer copyWith({
    int? id,
    String? firstname,
    String? lastname,
    String? city,
    String? phone,
  }) {
    return Customer(
      id: id ?? this.id,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      city: city ?? this.city,
      phone: phone ?? this.phone,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'firstname': firstname,
      'lastname': lastname,
      'city': city,
      'phone': phone,
    };
  }

  factory Customer.fromMap(Map<dynamic, dynamic> map) {
    return Customer(
      id: (map['id'] ?? 0) as int,
      firstname: (map['firstname'] ?? '') as String,
      lastname: (map['lastname'] ?? '') as String,
      city: (map['city'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
    );
  }

  String get fullname => "$firstname $lastname";

  @override
  List<Object> get props {
    return [
      id,
      firstname,
      lastname,
      city,
      phone,
    ];
  }
}
