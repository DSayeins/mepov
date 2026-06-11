import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/client.dart';

abstract class ClientRepository {
  /// Retourne tous les clients.
  Future<Either<Failure, List<Client>>> getClients();

  /// Crée un nouveau client.
  Future<Either<Failure, Unit>> create(Client client);

  /// Met à jour un client existant.
  Future<Either<Failure, Unit>> update(Client client);

  /// Supprime un client par son identifiant.
  Future<Either<Failure, Unit>> delete(String id);
}
