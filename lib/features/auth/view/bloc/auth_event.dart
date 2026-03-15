part of 'auth_bloc.dart';

// ─────────────────────────────────────────────
//  AUTH EVENTS
// ─────────────────────────────────────────────

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

/// Initialisation — vérifie session au démarrage
final class AuthInit extends AuthEvent {}

/// Login — tente authentification
final class AuthLogin extends AuthEvent {
  const AuthLogin(this.credentials);

  final Map<String, dynamic> credentials;

  @override
  List<Object> get props => [credentials];
}

/// Logout — déconnexion
final class AuthLogout extends AuthEvent {
  const AuthLogout(this.id);

  final int id;

  @override
  List<Object> get props => [id];
}
