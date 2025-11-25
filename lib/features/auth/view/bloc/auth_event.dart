part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

final class AuthInit extends AuthEvent {}

final class AuthLogin extends AuthEvent {
  final Map<String, dynamic> credentials;

  const AuthLogin(this.credentials);
}

final class AuthLogout extends AuthEvent {
  final int id;

  const AuthLogout(this.id);
}

final class AuthFetchProfile extends AuthEvent {
  final String userId;

  const AuthFetchProfile({required this.userId});
}
