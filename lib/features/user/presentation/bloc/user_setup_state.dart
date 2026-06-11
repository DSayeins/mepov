part of 'user_setup_bloc.dart';

sealed class UserSetupState extends Equatable {
  const UserSetupState();
  @override
  List<Object> get props => [];
}

final class UserSetupInitial extends UserSetupState {}

final class UserSetupLoading extends UserSetupState {}

final class UserSetupSuccess extends UserSetupState {}

final class UserSetupFailure extends UserSetupState {
  const UserSetupFailure(this.message);
  final String message;
  @override
  List<Object> get props => [message];
}
