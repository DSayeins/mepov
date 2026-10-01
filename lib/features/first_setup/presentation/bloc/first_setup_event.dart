part of 'first_setup_bloc.dart';

sealed class FirstSetupEvent extends Equatable {
  const FirstSetupEvent();

  @override
  List<Object> get props => [];
}

final class FirstSetupUserSubmitted extends FirstSetupEvent {
  const FirstSetupUserSubmitted({
    required this.name,
    required this.username,
    required this.password,
  });

  final String name;
  final String username;
  final String password;

  @override
  List<Object> get props => [name, username, password];
}

final class FirstSetupServerSubmitted extends FirstSetupEvent {
  const FirstSetupServerSubmitted(this.server);

  final Server server;

  @override
  List<Object> get props => [server];
}

final class FirstSetupShopSubmitted extends FirstSetupEvent {
  const FirstSetupShopSubmitted(this.shop);

  final Shop shop;

  @override
  List<Object> get props => [shop];
}
