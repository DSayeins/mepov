import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/features/dashboard/data/datasource/dashboard_local_datasource.dart';
import 'package:mepov/features/dashboard/domain/repository/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({required DashboardLocalDatasource localDatasource}) : _local = localDatasource;

  final DashboardLocalDatasource _local;

  @override
  Future<Either<Failure, DashboardData>> getDashboard() async {
    try {
      final data = await _local.get();
      return Right(data);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
