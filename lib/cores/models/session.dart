// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Session extends Equatable {
  final int id;
  final int userId;
  final DateTime time;

  const Session({required this.id, required this.userId, required this.time});

  Session copyWith({int? id, int? userId, DateTime? time}) {
    return Session(id: id ?? this.id, userId: userId ?? this.userId, time: time ?? this.time);
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'userId': userId, 'time': time.millisecondsSinceEpoch};
  }

  factory Session.fromMap(Map<dynamic, dynamic> map) {
    return Session(
      id: (map['id'] ?? 0) as int,
      userId: (map['userId'] ?? 0) as int,
      time: DateTime.fromMillisecondsSinceEpoch((map['time'] ?? 0) as int),
    );
  }

  @override
  List<Object> get props => [id, userId, time];
}
