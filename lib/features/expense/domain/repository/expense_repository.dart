import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/expense.dart';

abstract class ExpenseRepository {
  /// Retourne toutes les dépenses, triées par date décroissante.
  Future<Either<Failure, List<Expense>>> getAll();

  /// Crée une nouvelle dépense et retourne l'entité persistée.
  Future<Either<Failure, Unit>> create(Expense expense);

  /// Met à jour une dépense existante et retourne l'entité mise à jour.
  Future<Either<Failure, Unit>> update(Expense expense);

  /// Supprime la dépense correspondant à [id].
  Future<Either<Failure, Unit>> delete(String id);

  /// Exporte [expenses] vers un fichier Excel (une ligne par dépense).
  Future<Either<Failure, String>> export(List<Expense> expenses);

  /// Exporte un récapitulatif des dépenses agrégées par catégorie.
  Future<Either<Failure, String>> exportCategorySummary(List<Expense> expenses);
}
