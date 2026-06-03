import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/shop.dart';

abstract class ShopRepository {
  /// Retourne la liste des boutiques — remote en priorité, cache en fallback.
  Future<Either<Failure, List<Shop>>> getAll();

  /// Sélectionne une boutique et met à jour le baseUrl de l'API.
  Future<Either<Failure, Unit>> selectShop(Shop shop);
}
