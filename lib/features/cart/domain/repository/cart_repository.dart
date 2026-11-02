import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/sale_item.dart';

abstract class CartRepository {
  /// Retourne les articles du panier en cours.
  Future<Either<Failure, List<SaleItem>>> getItems();

  /// Ajoute un article au panier.
  Future<Either<Failure, Unit>> addItem(SaleItem dto);

  /// Retire un article du panier.
  Future<Either<Failure, Unit>> removeItem(String productId);

  /// Met à jour la quantité d'un article.
  Future<Either<Failure, Unit>> updateQuantity(String productId, int quantity);

  /// Met à jour la réduction d'un article.
  Future<Either<Failure, Unit>> updateReduction(String productId, int reduction);

  /// Remise globale de la vente en cours (montant).
  Future<Either<Failure, int>> getDiscount();

  /// Enregistre la remise globale de la vente en cours.
  Future<Either<Failure, Unit>> updateDiscount(int discount);

  /// Vide le panier et remet la remise globale à zéro.
  Future<Either<Failure, Unit>> clear();
}
