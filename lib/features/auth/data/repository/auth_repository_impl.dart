import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/credential.dart';
import 'package:mepov/cores/network/dio_exception_ext.dart';
import 'package:mepov/cores/services/token_storage_service.dart';
import 'package:mepov/features/auth/data/datasource/auth_remote_datasource.dart';
import 'package:mepov/features/auth/domain/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required AuthRemoteDatasource remoteDatasource, required TokenStorageService tokenStorage})
    : _remoteDatasource = remoteDatasource,
      _tokenStorage = tokenStorage;

  final AuthRemoteDatasource _remoteDatasource;
  final TokenStorageService _tokenStorage;

  @override
  Future<Either<Failure, Unit>> login(Credential credential) async {
    try {
      final token = await _remoteDatasource.login(credential);
      await _tokenStorage.save(token);
      return const Right(unit);
    } on DioException catch (e) {
      return Left(e.toFailure());
    } on Failure catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _remoteDatasource.logout();
      await _tokenStorage.delete();
      return const Right(unit);
    } on DioException catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> hasSession() async {
    final exists = await _tokenStorage.exists();
    return Right(exists);
  }
}
