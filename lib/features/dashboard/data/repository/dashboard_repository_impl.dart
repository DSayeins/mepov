import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/network/dio_exception_ext.dart';
import 'package:mepov/features/dashboard/data/datasource/dashboard_remote_datasource.dart';
import 'package:mepov/features/dashboard/domain/repository/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({required DashboardRemoteDatasource remoteDatasource})
      : _remote = remoteDatasource;

  final DashboardRemoteDatasource _remote;

  @override
  Future<Either<Failure, DashboardData>> getDashboard() async {
    try {
      return Right(await _remote.get());
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }
}
