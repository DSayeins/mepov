import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/product/domain/models/product_sales_stat.dart';
import 'package:mepov/features/product/domain/models/product_stats.dart';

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

  /// Indicateurs de l'onglet « Statistiques » : plus et moins vendus sur la période [from] (inclus) –
  /// [to] (exclu), sans borne sur tout l'historique, classés selon [sort] ; articles peu mouvementés.
  Future<Either<Failure, ProductStats>> getStats({
    DateTime? from,
    DateTime? to,
    ProductSalesSort sort = ProductSalesSort.quantity,
  });
}
