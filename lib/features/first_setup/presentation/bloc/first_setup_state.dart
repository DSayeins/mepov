part of 'first_setup_bloc.dart';

sealed class FirstSetupState extends Equatable {
  const FirstSetupState();

  @override
  List<Object> get props => [];
}

final class FirstSetupInitial extends FirstSetupState {}

final class FirstSetupLoading extends FirstSetupState {}

/// Étape 1 validée — l'utilisateur admin a été créé.
final class FirstSetupUserCreated extends FirstSetupState {}

/// Étape 2 validée — le serveur a été enregistré.
final class FirstSetupServerCreated extends FirstSetupState {}

/// Configuration terminée — utilisateur + serveur enregistrés.
final class FirstSetupComplete extends FirstSetupState {}

final class FirstSetupFailure extends FirstSetupState {
  const FirstSetupFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
