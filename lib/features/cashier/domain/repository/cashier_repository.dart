import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';

abstract class CashierRepository {
  Future<Either<Failure, List<CashierEntry>>> getAll();

  /// Exporte les entrées vers Excel et retourne le chemin du fichier généré.
  Future<Either<Failure, String>> export(List<CashierEntry> entries);
}
