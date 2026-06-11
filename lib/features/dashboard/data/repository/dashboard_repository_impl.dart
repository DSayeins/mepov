import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/network/dio_exception_ext.dart';
import 'package:mepov/features/dashboard/data/datasource/dashboard_remote_datasource.dart';
import 'package:mepov/features/dashboard/data/service/dashboard_cache_service.dart';
import 'package:mepov/features/dashboard/domain/repository/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({
    required DashboardRemoteDatasource remoteDatasource,
    required DashboardCacheService cache,
  }) : _remote = remoteDatasource,
       _cache  = cache;

  final DashboardRemoteDatasource _remote;
  final DashboardCacheService     _cache;

  @override
  Future<Either<Failure, (DashboardData, DateTime?)>> getDashboard() async {
    try {
      final data = await _remote.get();
      await _cache.save(data);
      return Right((data, null));
    } on DioException catch (e) {
      if (e.response == null) {
        final cached = await _cache.load();
        if (cached != null) return Right((cached.$1, cached.$2));
        return Left(ServerFailure(message: AppTexts.dashboardOfflineNoCache));
      }
      return Left(e.toFailure());
    }
  }
}
