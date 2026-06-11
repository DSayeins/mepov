part of 'credit_bloc.dart';

sealed class CreditState extends Equatable {
  const CreditState();

  @override
  List<Object> get props => [];
}

final class CreditInitial extends CreditState {}

final class CreditLoading extends CreditState {}

final class CreditLoaded extends CreditState {
  const CreditLoaded(this.clients);

  final List<Client> clients;

  @override
  List<Object> get props => [clients];
}

final class CreditExported extends CreditState {
  const CreditExported(this.path);

  final String path;

  @override
  List<Object> get props => [path];
}

final class CreditFailure extends CreditState {
  const CreditFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
