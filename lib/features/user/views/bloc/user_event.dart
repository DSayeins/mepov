part of 'user_bloc.dart';

sealed class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object> get props => [];
}

final class UserInit extends UserEvent {}

final class UserStore extends UserEvent {
  final Map<String, dynamic> data;

  const UserStore(this.data);
}

final class UserUpdate extends UserEvent {
  final User user;

  const UserUpdate(this.user);
}

final class UserDelete extends UserEvent {
  final int id;

  const UserDelete(this.id);
}

final class UserToggleState extends UserEvent {
  final User user;

  const UserToggleState(this.user);
}
