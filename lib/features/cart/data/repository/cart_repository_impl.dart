import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/cart/domain/repository/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final List<SaleItem> _items = [];

  @override
  Future<Either<Failure, List<SaleItem>>> getItems() async => Right(List.unmodifiable(_items));

  @override
  Future<Either<Failure, Unit>> addItem(SaleItem item) async {
    if (_items.any((i) => i.productId == item.productId)) return const Right(unit);
    _items.add(item);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> removeItem(String productId) async {
    _items.removeWhere((i) => i.productId == productId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> updateQuantity(String productId, int quantity) async {
    final index = _items.indexWhere((i) => i.productId == productId);
    if (index == -1) return const Right(unit);
    final item = _items[index];
    _items[index] = SaleItem(
      productId: item.productId,
      productName: item.productName,
      quantity: quantity,
      unitPrice: item.unitPrice,
      reduction: item.reduction,
      id: '',
      saleId: '',
    );
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> updateReduction(String productId, int reduction) async {
    final index = _items.indexWhere((i) => i.productId == productId);
    if (index == -1) return const Right(unit);
    final item = _items[index];
    _items[index] = SaleItem(
      productId: item.productId,
      productName: item.productName,
      quantity: item.quantity,
      unitPrice: item.unitPrice,
      reduction: reduction,
      id: '',
      saleId: '',
    );
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> clear() async {
    _items.clear();
    return const Right(unit);
  }
}
