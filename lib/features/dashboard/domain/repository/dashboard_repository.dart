import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/dashboard_data.dart';

abstract class DashboardRepository {
  /// Retourne les données du dashboard.
  /// Le second élément du tuple est la date de mise en cache (non null si hors-ligne).
  Future<Either<Failure, (DashboardData, DateTime?)>> getDashboard();
}
