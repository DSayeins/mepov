import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/log/domain/repository/activity_log_repository.dart';

/// Supprime les entrées du journal de plus de 12 mois ; appelé au démarrage.
class PurgeActivityLogs {
  const PurgeActivityLogs(this._repository);

  final ActivityLogRepository _repository;

  /// Renvoie le nombre d'entrées supprimées.
  Future<Either<Failure, int>> call({DateTime? now}) {
    final today = now ?? DateTime.now();
    return _repository.purgeOlderThan(DateTime(today.year - 1, today.month, today.day));
  }
}
