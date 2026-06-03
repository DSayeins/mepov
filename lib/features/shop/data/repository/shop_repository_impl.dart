import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/network/dio_exception_ext.dart';
import 'package:mepov/features/shop/data/datasource/shop_local_datasource.dart';
import 'package:mepov/features/shop/data/datasource/shop_remote_datasource.dart';
import 'package:mepov/features/shop/domain/repository/shop_repository.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl({
    required ShopRemoteDatasource remoteDatasource,
    required ShopLocalDatasource localDatasource,
    required Dio dio,
  })  : _remote = remoteDatasource,
        _local = localDatasource,
        _dio = dio,
        _serverBaseUrl = dio.options.baseUrl;

  final ShopRemoteDatasource _remote;
  final ShopLocalDatasource _local;
  final Dio _dio;

  /// URL du serveur capturée à la création — avant toute sélection de boutique.
  final String _serverBaseUrl;

  @override
  Future<Either<Failure, List<Shop>>> getAll() async {
    try {
      final shops = await _remote.getAll();
      await _local.saveAll(shops);
      return Right(shops);
    } on DioException catch (e) {
      try {
        final cached = await _local.getAll();
        if (cached.isNotEmpty) return Right(cached);
      } catch (_) {}
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> selectShop(Shop shop) async {
    try {
      _dio.options.baseUrl = '$_serverBaseUrl/shops/${shop.id}';
      return const Right(unit);
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}
