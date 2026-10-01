import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';

abstract class CashierRepository {
  /// Opérations de caisse par jour ; [from] inclus, [to] exclu.
  Future<Either<Failure, List<CashierEntry>>> getAll({DateTime? from, DateTime? to});

  /// Exporte les entrées vers Excel et retourne le chemin du fichier généré.
  Future<Either<Failure, String>> export(List<CashierEntry> entries);
}
