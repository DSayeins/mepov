import 'package:equatable/equatable.dart';

class Shop extends Equatable {
  const Shop({required this.id, required this.name});

  final String id;
  final String name;

  String get slug => name.toLowerCase().replaceAll(' ', '-');

  factory Shop.fromMap(Map<String, dynamic> map) => Shop(
    id: map['id'] as String,
    name: map['name'] as String,
  );

  @override
  List<Object> get props => [id, name];
}
