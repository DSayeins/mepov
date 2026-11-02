import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/cart/data/datasource/cart_local_datasource.dart';
import 'package:mepov/features/cart/domain/repository/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl(this._local);

  final CartLocalDatasource _local;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<SaleItem>>> getItems() => _guard(_local.getItems);

  @override
  Future<Either<Failure, Unit>> addItem(SaleItem item) => _guard(() async {
    await _local.add(item);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> removeItem(String productId) => _guard(() async {
    await _local.remove(productId);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> updateQuantity(String productId, int quantity) => _guard(() async {
    await _local.updateQuantity(productId, quantity);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> updateReduction(String productId, int reduction) => _guard(() async {
    await _local.updateReduction(productId, reduction);
    return unit;
  });

  @override
  Future<Either<Failure, int>> getDiscount() => _guard(_local.getDiscount);

  @override
  Future<Either<Failure, Unit>> updateDiscount(int discount) => _guard(() async {
    await _local.setDiscount(discount);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> clear() => _guard(() async {
    await _local.clear();
    return unit;
  });
}
