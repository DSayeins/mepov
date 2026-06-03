import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/server.dart';

abstract class ServerRepository {
  /// Retourne le serveur marqué comme actif, ou `null` si aucun n'est configuré.
  Future<Either<Failure, Server?>> getActiveServer();

  /// Retourne la liste de tous les serveurs enregistrés.
  Future<Either<Failure, List<Server>>> getAll();

  /// Enregistre un nouveau serveur.
  Future<Either<Failure, Unit>> add(Server server);

  /// Désactive tous les serveurs puis active celui correspondant à [id].
  Future<Either<Failure, Unit>> activate(int id);

  /// Met à jour les informations du serveur correspondant à [server.id].
  Future<Either<Failure, Unit>> update(Server server);

  /// Supprime le serveur correspondant à [id].
  Future<Either<Failure, Unit>> delete(int id);
}
