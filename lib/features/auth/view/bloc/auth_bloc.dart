import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/features/auth/controller/auth_controller.dart';

part 'auth_event.dart';
part 'auth_state.dart';

// ─────────────────────────────────────────────
//  AUTH BLOC
// ─────────────────────────────────────────────
//  Améliorations :
//  1. Prévention des appels multiples (flag _isProcessing)
//  2. Meilleure gestion des états intermédiaires
//  3. Catch générique pour erreurs inattendues
//  4. Helpers pour accès rapide à l'état
//  5. Commentaires pour chaque méthode
// ─────────────────────────────────────────────

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthController _controller;
  bool _isProcessing = false;

  AuthBloc(this._controller) : super(AuthInitial()) {
    on<AuthInit>(_onInit);
    on<AuthLogin>(_onLogin);
    on<AuthLogout>(_onLogout);
  }

  /// Initialisation — vérifie la session au démarrage
  /// Ne doit être appelé qu'une seule fois au lancement
  Future<void> _onInit(AuthInit event, Emitter<AuthState> emit) async {
    try {
      final user = await _controller.getSession();

      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthicated());
      }
    } catch (_) {
      // En cas d'erreur, on affiche le formulaire de login
      emit(AuthUnauthicated());
    }
  }

  /// Login — authentifie l'utilisateur
  /// Drop les appels multiples si déjà en cours
  Future<void> _onLogin(AuthLogin event, Emitter<AuthState> emit) async {
    // Prévention des appels multiples
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      emit(AuthLoading());

      final user = await _controller.login(event.credentials);

      // Succès → navigation gérée par le listener
      emit(AuthAuthenticated(user));
    } catch (e) {
      // Erreur → retour à l'état unauthenticated pour réessayer
      emit(AuthUnauthicated());

      // L'erreur est gérée par le listener via AuthFailure
      if (!emit.isDone) {
        emit(AuthFailure(error: _extractErrorMessage(e)));
      }
    } finally {
      _isProcessing = false;
    }
  }

  /// Logout — déconnecte l'utilisateur
  /// Drop les appels multiples si déjà en cours
  Future<void> _onLogout(AuthLogout event, Emitter<AuthState> emit) async {
    // Prévention des appels multiples
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      emit(AuthLoading());
      await _controller.logout(event.id);
      emit(AuthUnauthicated());
    } catch (_) {
      // En cas d'erreur, on considère quand même comme déconnecté
      emit(AuthUnauthicated());
    } finally {
      _isProcessing = false;
    }
  }

  // ───────────────────────────────────────────
  //  HELPERS PUBLIQUES
  // ───────────────────────────────────────────

  /// Vérifie si un utilisateur est connecté
  bool get isAuthenticated => state is AuthAuthenticated;

  /// Retourne l'utilisateur connecté ou null
  User? get user => state is AuthAuthenticated ? (state as AuthAuthenticated).user : null;

  /// Vérifie si une opération est en cours
  bool get isProcessing => _isProcessing;

  /// Extrait le message d'erreur d'une exception
  String _extractErrorMessage(dynamic exception) {
    if (exception is Exception) {
      final message = exception.toString();
      return message.replaceFirst('Exception: ', '').replaceFirst('CustomException: ', '');
    }
    return 'Une erreur est survenue';
  }

  /// Reset le flag de processing (pour tests ou recovery)
  void resetProcessing() => _isProcessing = false;
}
