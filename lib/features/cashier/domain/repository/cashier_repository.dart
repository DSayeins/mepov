import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/domain/models/cashier_history.dart';

abstract class CashierRepository {
  /// Historique de caisse sur la période [from] (inclus) – [to] (exclu) : caisse en cours si maintenant
  /// est dans la période, caisses clôturées selon leur fin, jours d'avant la mise en service.
  Future<Either<Failure, CashierHistory>> getHistory({DateTime? from, DateTime? to});

  /// Exporte les entrées vers Excel et retourne le chemin du fichier généré.
  Future<Either<Failure, String>> export(List<CashierEntry> entries);
}
