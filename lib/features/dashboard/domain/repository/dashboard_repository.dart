import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/dashboard_data.dart';

abstract class DashboardRepository {
  /// Retourne les données du dashboard.
  Future<Either<Failure, DashboardData>> getDashboard();
}
