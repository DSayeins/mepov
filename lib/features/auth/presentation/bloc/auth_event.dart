part of 'auth_bloc.dart';

// ─────────────────────────────────────────────
//  AUTH EVENTS
// ─────────────────────────────────────────────

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

/// Initialisation — vérifie le token au démarrage
final class AuthInitEvent extends AuthEvent {}

/// Login — tente authentification
final class LoginRequested extends AuthEvent {
  const LoginRequested(this.credential);

  final Credential credential;
}

/// Logout — déconnexion
final class LogoutRequested extends AuthEvent {}
