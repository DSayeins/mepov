part of 'user_setup_bloc.dart';

sealed class UserSetupEvent extends Equatable {
  const UserSetupEvent();
  @override
  List<Object> get props => [];
}

final class UserSetupSubmitted extends UserSetupEvent {
  const UserSetupSubmitted({required this.name, required this.pin});
  final String name;
  final String pin;
  @override
  List<Object> get props => [name, pin];
}
