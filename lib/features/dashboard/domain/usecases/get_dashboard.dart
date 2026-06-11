import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/features/dashboard/domain/repository/dashboard_repository.dart';

class GetDashboard {
  const GetDashboard(this._repository);

  final DashboardRepository _repository;

  Future<Either<Failure, (DashboardData, DateTime?)>> call() => _repository.getDashboard();
}
