import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/services/token_storage_service.dart';
import 'package:mepov/features/launch/data/datasource/launch_local_datasource.dart';
import 'package:mepov/features/launch/domain/models/launch_result.dart';
import 'package:mepov/features/launch/domain/repository/launch_repository.dart';

class LaunchRepositoryImpl implements LaunchRepository {
  LaunchRepositoryImpl({
    required LaunchLocalDatasource datasource,
    required TokenStorageService tokenStorage,
    required Dio dio,
  }) : _datasource = datasource,
       _tokenStorage = tokenStorage,
       _dio = dio;

  final LaunchLocalDatasource _datasource;
  final TokenStorageService _tokenStorage;
  final Dio _dio;

  @override
  Future<Either<Failure, LaunchResult>> initialize() async {
    try {
      final server = await _datasource.getActiveServer();

      if (server == null) return const Right(LaunchNoServerResult());

      _dio.options.baseUrl = server.baseUrl;

      final hasSession = await _tokenStorage.exists();

      return Right(hasSession ? LaunchAuthenticatedResult() : LaunchUnauthenticatedResult());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
