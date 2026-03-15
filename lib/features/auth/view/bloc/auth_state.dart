part of 'auth_bloc.dart';

// ─────────────────────────────────────────────
//  AUTH STATES
// ─────────────────────────────────────────────

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

/// État initial
final class AuthInitial extends AuthState {}

/// Chargement en cours
final class AuthLoading extends AuthState {}

/// Traitement en cours (login/logout)
final class AuthProcess extends AuthState {}

/// Session trouvée → navigation vers AppScreen
final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final User user;

  @override
  List<Object> get props => [user];
}

/// Aucune session → afficher formulaire de login
final class AuthUnauthicated extends AuthState {}

/// Échec avec message d'erreur
final class AuthFailure extends AuthState {
  const AuthFailure({required this.error});

  final String error;

  @override
  List<Object> get props => [error];
}
