import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/models/shop.dart';

abstract class FirstSetupRepository {
  /// Crée le premier utilisateur administrateur.
  Future<Either<Failure, void>> createAdminUser({
    required String name,
    required String username,
    required String password,
  });

  /// Enregistre la configuration du serveur.
  Future<Either<Failure, void>> saveServer(Server server);

  /// Enregistre la boutique active.
  Future<Either<Failure, void>> saveShop(Shop shop);

  /// Marque la configuration initiale comme effectuée.
  Future<Either<Failure, void>> markConfigured();
}
