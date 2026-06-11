import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';

abstract class SaleRepository {
  /// Retourne toutes les ventes, triées par date décroissante.
  Future<Either<Failure, List<Sale>>> getSales();

  /// Retourne les lignes d'une vente.
  Future<Either<Failure, List<SaleItem>>> getItems(String saleId);

  /// Enregistre une nouvelle vente avec ses lignes et mouvements de stock.
  Future<Either<Failure, Unit>> create(Sale sale);

  /// Exporte [sales] vers un fichier Excel dans le dossier documents.
  Future<Either<Failure, String>> export(List<Sale> sales);

  /// Exporte un récapitulatif des produits vendus agrégés par article.
  Future<Either<Failure, String>> exportProductSummary(List<Sale> sales);
}
