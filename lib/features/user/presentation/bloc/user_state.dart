part of 'user_bloc.dart';

sealed class UserState extends Equatable {
  const UserState();
  @override
  List<Object?> get props => [];
}

final class UserInitial extends UserState {}

final class UserLoading extends UserState {}

final class UserLoaded extends UserState {
  const UserLoaded(this.users);
  final List<User> users;
  @override
  List<Object?> get props => [users];
}

final class UserProcessing extends UserState {
  const UserProcessing(this.users);
  final List<User> users;
  @override
  List<Object?> get props => [users];
}

final class UserCreated extends UserState {
  const UserCreated(this.users);
  final List<User> users;
  @override
  List<Object?> get props => [users];
}

final class UserUpdated extends UserState {
  const UserUpdated(this.users);
  final List<User> users;
  @override
  List<Object?> get props => [users];
}

final class UserDeleted extends UserState {
  const UserDeleted(this.users);
  final List<User> users;
  @override
  List<Object?> get props => [users];
}

final class UserFailure extends UserState {
  const UserFailure(this.message, {this.users});
  final String message;
  final List<User>? users;
  @override
  List<Object?> get props => [message, users];
}
