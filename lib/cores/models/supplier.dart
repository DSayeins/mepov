// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Supplier extends Equatable {
  const Supplier({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.address = '',
    this.notes = '',
  });

  final int id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String notes;

  Supplier copyWith({int? id, String? name, String? phone, String? email, String? address, String? notes}) {
    return Supplier(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'phone': phone,
    'email': email,
    'address': address,
    'notes': notes,
  };

  factory Supplier.fromMap(Map<dynamic, dynamic> map) => Supplier(
    id: (map['id'] as num?)?.toInt() ?? 0,
    name: (map['name'] ?? '') as String,
    phone: (map['phone'] ?? '') as String,
    email: (map['email'] ?? '') as String,
    address: (map['address'] ?? '') as String,
    notes: (map['notes'] ?? '') as String,
  );

  @override
  List<Object> get props => [id, name, phone, email, address, notes];
}
