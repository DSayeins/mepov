import 'package:equatable/equatable.dart';

class Session extends Equatable {
  const Session({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.expiresAt,
  });

  final int id;
  final int userId;
  final DateTime createdAt;
  final DateTime expiresAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  factory Session.fromMap(Map<String, dynamic> map) => Session(
    id:        map['id'] as int,
    userId:    map['user_id'] as int,
    createdAt: DateTime.parse(map['created_at'] as String),
    expiresAt: DateTime.parse(map['expires_at'] as String),
  );

  Map<String, dynamic> toMap() => {
    'user_id':    userId,
    'created_at': createdAt.toIso8601String(),
    'expires_at': expiresAt.toIso8601String(),
  };

  @override
  List<Object> get props => [id, userId, expiresAt];
}
