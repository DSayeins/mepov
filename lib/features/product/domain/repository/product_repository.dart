import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/product.dart';

abstract class ProductRepository {
  /// Retourne la liste complète des produits.
  /// Le booléen est [true] si les données proviennent du cache local (hors-ligne).
  Future<Either<Failure, List<Product>>> getAll();

  /// Retourne le produit correspondant à [id].
  Future<Either<Failure, Product>> getById(String id);

  /// Crée un nouveau produit.
  Future<Either<Failure, Unit>> create(Product product);

  /// Met à jour le produit identifié par [product.id].
  Future<Either<Failure, Unit>> update(Product product);

  /// Supprime le produit correspondant à [id].
  Future<Either<Failure, Unit>> delete(String id);

  /// Exporte [products] vers un fichier Excel choisi par l'utilisateur.
  /// Retourne le chemin du fichier sauvegardé, ou null si l'utilisateur annule.
  Future<Either<Failure, String?>> export(List<Product> products);

  /// Produits en stock avec peu de mouvements récents.
  Future<Either<Failure, List<Product>>> getLowMovementProducts({int days = 30, int maxMovements = 3});

  /// Produits les plus vendus (hors remboursements).
  Future<Either<Failure, List<Map<String, dynamic>>>> getBestSellers({int limit = 5});

  /// Produits les moins vendus (hors remboursements).
  Future<Either<Failure, List<Map<String, dynamic>>>> getWorstSellers({int limit = 5});
}
