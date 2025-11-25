part of 'user_bloc.dart';

sealed class UserState extends Equatable {
  const UserState();

  @override
  List<Object> get props => [];
}

final class UserInitial extends UserState {}

final class UserLoading extends UserState {}

final class UserFailure extends UserState {
  final String message;

  const UserFailure(this.message);
}

final class UserSuccess extends UserState {}

final class UserDeleteSuccess extends UserState {}

final class UserProcess extends UserState {}

final class UserProvideData extends UserState {
  final List<User> users;

  const UserProvideData(this.users);
}
