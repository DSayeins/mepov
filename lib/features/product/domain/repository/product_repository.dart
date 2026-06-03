import 'package:dartz/dartz.dart';
import 'package:mepov/cores/dtos/product_dto.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/product.dart';

abstract class ProductRepository {
  /// Retourne la liste complète des produits.
  Future<Either<Failure, List<Product>>> getAll();

  /// Retourne le produit correspondant à [id].
  Future<Either<Failure, Product>> getById(int id);

  /// Crée un nouveau produit à partir des données [dto].
  Future<Either<Failure, Unit>> create(ProductDto dto);

  /// Met à jour le produit identifié par [dto.id].
  Future<Either<Failure, Unit>> update(ProductDto dto);

  /// Supprime le produit correspondant à [id].
  Future<Either<Failure, Unit>> delete(int id);
}
