import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/credential.dart';

/// Contrat définissant les opérations d'authentification.
abstract class AuthRepository {
  /// Ouvre une session utilisateur avec les [credential] fournis.
  /// Retourne [Unit] en cas de succès, [Failure] sinon.
  Future<Either<Failure, Unit>> login(Credential credential);

  /// Vérifie si une session active existe.
  /// Retourne [true] si un token est présent, [false] sinon.
  Future<Either<Failure, bool>> hasSession();

  /// Ferme la session utilisateur en cours.
  /// Retourne [Unit] en cas de succès, [Failure] sinon.
  Future<Either<Failure, Unit>> logout();
}
