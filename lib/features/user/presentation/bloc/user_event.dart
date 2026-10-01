part of 'user_bloc.dart';

sealed class UserEvent extends Equatable {
  const UserEvent();
  @override
  List<Object> get props => [];
}

final class LoadUsersRequested extends UserEvent {
  const LoadUsersRequested();
}

final class CreateUserRequested extends UserEvent {
  const CreateUserRequested({
    required this.name,
    required this.username,
    required this.password,
    required this.role,
  });
  final String name;
  final String username;
  final String password;
  final UserRole role;
  @override
  List<Object> get props => [name, username, password, role];
}

final class UpdateUserRequested extends UserEvent {
  const UpdateUserRequested({
    required this.id,
    required this.name,
    required this.username,
    required this.role,
    this.password,
  });
  final int id;
  final String name;
  final String username;
  final UserRole role;
  final String? password;
  @override
  List<Object> get props => [id, name, username, role, ?password];
}

final class DeleteUserRequested extends UserEvent {
  const DeleteUserRequested(this.id);
  final int id;
  @override
  List<Object> get props => [id];
}
