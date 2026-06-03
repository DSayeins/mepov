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

/// Session trouvée → navigation vers AppScreen
final class AuthAuthenticated extends AuthState {}

/// Aucune session → afficher formulaire de login
final class AuthUnauthenticated extends AuthState {}

/// Échec avec message d'erreur et erreurs de validation par champ optionnelles.
final class AuthFailure extends AuthState {
  const AuthFailure(this.message, {this.errors});

  final String message;
  final Map<String, List<String>>? errors;

  @override
  List<Object> get props => [message, errors ?? {}];
}

