import 'package:equatable/equatable.dart';

class Shop extends Equatable {
  const Shop({required this.id, required this.name});

  final int id;
  final String name;

  factory Shop.fromMap(Map<String, dynamic> map) => Shop(
    id: map['id'] as int,
    name: map['name'] as String,
  );

  @override
  List<Object> get props => [id, name];
}
