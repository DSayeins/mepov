// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Launch extends Equatable {
  final int id;
  final bool state;

  const Launch({required this.id, required this.state});

  Launch copyWith({int? id, bool? state}) {
    return Launch(id: id ?? this.id, state: state ?? this.state);
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'state': state};
  }

  factory Launch.fromMap(Map<dynamic, dynamic> map) {
    return Launch(id: (map['id'] ?? 0) as int, state: (map['state'] ?? false) as bool);
  }

  @override
  List<Object> get props => [id, state];
}
