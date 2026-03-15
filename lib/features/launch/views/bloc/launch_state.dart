part of 'launch_bloc.dart';

// ─────────────────────────────────────────────
//  LAUNCH STATES
// ─────────────────────────────────────────────

sealed class LaunchState extends Equatable {
  const LaunchState();

  @override
  List<Object> get props => [];
}

/// État initial
final class LaunchInitial extends LaunchState {
  const LaunchInitial();
}

/// Chargement en cours
final class LaunchLoading extends LaunchState {
  const LaunchLoading();
}

/// Aucune session active → afficher AuthScreen
final class LaunchSuccess extends LaunchState {
  const LaunchSuccess();
}

/// Session trouvée → aller directement sur AppScreen
final class LaunchSession extends LaunchState {
  final User user;

  const LaunchSession(this.user);

  @override
  List<Object> get props => [user];
}

/// Erreur survenue
final class LaunchFailure extends LaunchState {
  final String message;

  const LaunchFailure(this.message);

  @override
  List<Object> get props => [message];
}
