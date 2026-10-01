import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/transfer.dart';
import 'package:mepov/cores/network/dio_exception_ext.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_local_datasource.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_remote_datasource.dart';
import 'package:mepov/features/transfer/domain/repository/transfer_repository.dart';

class TransferRepositoryImpl implements TransferRepository {
  const TransferRepositoryImpl({required TransferRemoteDatasource remote, required TransferLocalDatasource local})
    : _remote = remote,
      _local = local;

  final TransferRemoteDatasource _remote;
  final TransferLocalDatasource _local;

  @override
  Future<Either<Failure, List<Transfer>>> getPending(String shop) async {
    try {
      return Right(await _local.getReceivedHistory());
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> send({
    required String fromShop,
    required String toShop,
    required String productName,
    required int quantity,
  }) async {
    try {
      final transfer = await _remote.send(fromShop: fromShop, toShop: toShop, productName: productName, quantity: quantity);
      await _local.insertSent(transfer);
      await _local.decrementStock(productName, quantity, toShop);
      return const Right(false);
    } on DioException catch (e) {
      if (_isOffline(e)) {
        await _local.enqueue('send', {
          'from_shop': fromShop,
          'to_shop': toShop,
          'product_name': productName,
          'quantity': quantity,
        });
        return const Right(true);
      }
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, List<Transfer>>> getHistory() async {
    try {
      return Right(await _local.getSentHistory());
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }

  bool _isOffline(DioException e) =>
      e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.sendTimeout ||
      e.type == DioExceptionType.receiveTimeout;
}
