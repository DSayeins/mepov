part of 'app_bloc.dart';

sealed class AppEvent extends Equatable {
  const AppEvent();

  @override
  List<Object> get props => [];
}

final class AppInit extends AppEvent {}

/// Émis quand l'initialisation externe est terminée (ex: fond d'ouverture saisi).
/// Court-circuite le re-chargement complet : émet directement AppSuccess.
final class AppSetReady extends AppEvent {
  const AppSetReady();
}
