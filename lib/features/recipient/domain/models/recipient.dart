import 'package:equatable/equatable.dart';

class Recipient extends Equatable {
  const Recipient({required this.id, required this.name});

  final int id;
  final String name;

  factory Recipient.fromMap(Map<String, dynamic> map) =>
      Recipient(id: map['id'] as int, name: map['name'] as String);

  @override
  List<Object?> get props => [id, name];
}
