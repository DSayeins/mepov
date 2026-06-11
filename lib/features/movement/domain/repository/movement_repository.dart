import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/movement.dart';

abstract class MovementRepository {
  /// Retourne tous les mouvements d'un produit.
  Future<Either<Failure, List<Movement>>> getByProduct(String productId);

  /// Crée un nouveau mouvement.
  Future<Either<Failure, Unit>> create(Movement product);

  /// Met à jour les champs éditables (origine, destination, motif).
  Future<Either<Failure, Unit>> update(Movement product);

  /// Exporte [movements] vers un fichier nommé d'après [productName] et retourne le chemin généré.
  Future<Either<Failure, String>> export(String productName, List<Movement> movements);
}
