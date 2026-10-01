import 'package:equatable/equatable.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';

class ActivityLog extends Equatable {
  const ActivityLog({
    required this.id,
    required this.action,
    required this.createdAt,
    this.userId,
    this.username,
    this.details,
  });

  final String id;
  final String? userId;
  final String? username;
  final ActivityAction action;
  final String? details;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
    'id':         id,
    'user_id':    userId,
    'username':   username,
    'action':     action.toDb(),
    'details':    details,
    'created_at': createdAt.toIso8601String(),
  };

  factory ActivityLog.fromMap(Map<String, dynamic> map) => ActivityLog(
    id:        map['id'] as String,
    userId:    map['user_id'] as String?,
    username:  map['username'] as String?,
    action:    ActivityAction.fromDb(map['action'] as String),
    details:   map['details'] as String?,
    createdAt: DateTime.parse(map['created_at'] as String),
  );

  @override
  List<Object?> get props => [id, userId, username, action, details, createdAt];
}
